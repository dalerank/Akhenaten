#include "io/movie_writer.h"

#ifdef GAME_HAS_VIDEO_RECORDING

#include "core/log.h"
#include "core/vfs/vfs.h"

#include "minih264e.h"

#include <algorithm>
#include <cstring>

namespace {

    constexpr int MAX_WIDTH = 1920;
    constexpr int MAX_HEIGHT = 1080;
    constexpr int TICKS_PER_FRAME = 512;
    constexpr int KEY_FRAME_SECONDS = 10;
    constexpr int QUANTIZER = 28;
    constexpr int ENCODE_SPEED = 8;
    constexpr int START_CODE_SIZE = 4;

    enum e_nal_type {
        NAL_KEY_PICTURE = 5,
        NAL_SEQUENCE_PARAMETERS = 7,
        NAL_PICTURE_PARAMETERS = 8,
    };

    struct yuv_weights {
        int y[3];
        int u[3];
        int v[3];
    };

    constexpr yuv_weights BT709 = {{47, 157, 16}, {-26, -86, 112}, {112, -102, -10}};
    constexpr yuv_weights BT601 = {{66, 129, 25}, {-38, -74, 112}, {112, -94, -18}};

    int red(color c) {
        return (c >> 16) & 0xff;
    }

    int green(color c) {
        return (c >> 8) & 0xff;
    }

    int blue(color c) {
        return c & 0xff;
    }

    color mix(color a, color b, uint32_t weight) {
        const uint32_t rb = (a & 0xff00ff) * (256 - weight) + (b & 0xff00ff) * weight;
        const uint32_t g = (a & 0x00ff00) * (256 - weight) + (b & 0x00ff00) * weight;
        return ((rb >> 8) & 0xff00ff) | ((g >> 8) & 0x00ff00);
    }

    int source_position(int target, int source_size, int target_size) {
        const int64_t at = (int64_t(2 * target + 1) * source_size * 128) / target_size - 128;
        return int(std::clamp<int64_t>(at, 0, int64_t(source_size - 1) * 256));
    }

    uint8_t* find_start_code(uint8_t* from, uint8_t* end) {
        static const uint8_t code[START_CODE_SIZE] = {0, 0, 0, 1};
        return std::search(from, end, std::begin(code), std::end(code));
    }

} // namespace

vec2i movie_writer::fit_size(vec2i source) {
    vec2i size = source;
    if (size.x > MAX_WIDTH) {
        size = {MAX_WIDTH, int(int64_t(source.y) * MAX_WIDTH / source.x)};
    }
    if (size.y > MAX_HEIGHT) {
        size = {int(int64_t(source.x) * MAX_HEIGHT / source.y), MAX_HEIGHT};
    }
    return {size.x & ~1, size.y & ~1};
}

movie_writer::~movie_writer() {
    if (_file) {
        vfs::file_close_os(_file);
    }
}

bool movie_writer::open(FILE* file, vec2i size, int frames_per_second) {
    _file = file;
    if (!_file) {
        return false;
    }

    H264E_create_param_t param{};
    param.width = size.x;
    param.height = size.y;
    param.gop = frames_per_second * KEY_FRAME_SECONDS;
    param.const_input_flag = 1;
    param.num_layers = 1;

    int encoder_size = 0;
    int scratch_size = 0;
    if (const int error = H264E_sizeof(&param, &encoder_size, &scratch_size)) {
        logs::error("Video: the encoder refuses the size %dx%d (%d)", size.x, size.y, error);
        return false;
    }
    _encoder.assign(encoder_size / sizeof(memory_block_t) + 1, {});
    _scratch.assign(scratch_size / sizeof(memory_block_t) + 1, {});
    if (const int error = H264E_init((H264E_persist_t*)_encoder.data(), &param)) {
        logs::error("Video: the encoder does not start (%d)", error);
        return false;
    }

    _size = size;
    _frames_per_second = frames_per_second;
    _hd_colors = size.x >= 1280 || size.y > 576;

    const int width = (size.x + 15) & ~15;
    const int height = (size.y + 15) & ~15;
    const size_t luma = size_t(width) * height;
    _planes.assign(luma * 3 / 2 / sizeof(memory_block_t), {});
    _plane[0] = _planes.data()->bytes;
    _plane[1] = _plane[0] + luma;
    _plane[2] = _plane[1] + luma / 4;
    _stride[0] = width;
    _stride[1] = _stride[2] = width / 2;

    return true;
}

const color* movie_writer::fit_picture(const color* pixels, vec2i size) {
    if (size == _size) {
        return pixels;
    }

    vec2i target = _size;
    if (int64_t(size.x) * _size.y > int64_t(size.y) * _size.x) {
        target.y = std::max<int>(1, int(int64_t(size.y) * _size.x / size.x));
    } else {
        target.x = std::max<int>(1, int(int64_t(size.x) * _size.y / size.y));
    }
    const vec2i corner{(_size.x - target.x) / 2, (_size.y - target.y) / 2};

    if (!(size == _fitted_from)) {
        _fitted_from = size;
        _fitted.assign(size_t(_size.x) * _size.y, 0);
        _fit_x.resize(target.x);
        for (int x = 0; x < target.x; ++x) {
            _fit_x[x] = source_position(x, size.x, target.x);
        }
    }

    for (int y = 0; y < target.y; ++y) {
        const int source_y = source_position(y, size.y, target.y);
        const color* top = pixels + size_t(source_y >> 8) * size.x;
        const color* bottom = (source_y >> 8) + 1 < size.y ? top + size.x : top;
        color* out = _fitted.data() + size_t(corner.y + y) * _size.x + corner.x;
        for (int x = 0; x < target.x; ++x) {
            const int left = _fit_x[x] >> 8;
            const int right = std::min(left + 1, size.x - 1);
            const uint32_t weight_x = _fit_x[x] & 0xff;
            out[x]
              = mix(mix(top[left], top[right], weight_x), mix(bottom[left], bottom[right], weight_x), source_y & 0xff);
        }
    }
    return _fitted.data();
}

void movie_writer::convert_picture(const color* pixels) {
    const yuv_weights& k = _hd_colors ? BT709 : BT601;
    const int half_width = _size.x / 2;
    for (int y = 0; y < _size.y; ++y) {
        const color* in = pixels + size_t(y) * _size.x;
        uint8_t* out = _plane[0] + size_t(y) * _stride[0];
        for (int x = 0; x < _size.x; ++x) {
            const color c = in[x];
            out[x] = uint8_t((k.y[0] * red(c) + k.y[1] * green(c) + k.y[2] * blue(c) + (16 << 8) + 128) >> 8);
        }
    }
    for (int y = 0; y < _size.y / 2; ++y) {
        const color* top = pixels + size_t(y) * 2 * _size.x;
        const color* bottom = top + _size.x;
        uint8_t* u = _plane[1] + size_t(y) * _stride[1];
        uint8_t* v = _plane[2] + size_t(y) * _stride[2];
        for (int x = 0; x < half_width; ++x) {
            const color a = top[x * 2], b = top[x * 2 + 1], c = bottom[x * 2], d = bottom[x * 2 + 1];
            const int r = red(a) + red(b) + red(c) + red(d);
            const int g = green(a) + green(b) + green(c) + green(d);
            const int bl = blue(a) + blue(b) + blue(c) + blue(d);
            u[x] = uint8_t((k.u[0] * r + k.u[1] * g + k.u[2] * bl + (128 << 10) + 512) >> 10);
            v[x] = uint8_t((k.v[0] * r + k.v[1] * g + k.v[2] * bl + (128 << 10) + 512) >> 10);
        }
    }
}

void movie_writer::add_frame(const color* pixels, vec2i size, int64_t frame) {
    if (_failed || !_file) {
        return;
    }
    convert_picture(fit_picture(pixels, size));

    H264E_run_param_t param{};
    param.encode_speed = ENCODE_SPEED;
    param.qp_min = QUANTIZER;
    param.qp_max = QUANTIZER;

    H264E_io_yuv_t picture{};
    for (int i = 0; i < 3; ++i) {
        picture.yuv[i] = _plane[i];
        picture.stride[i] = _stride[i];
    }

    uint8_t* data = nullptr;
    int data_size = 0;
    const int error = H264E_encode((H264E_persist_t*)_encoder.data(), (H264E_scratch_t*)_scratch.data(), &param,
      &picture, &data, &data_size);
    if (error) {
        logs::error("Video: a frame is not encoded (%d)", error);
        _failed = true;
        return;
    }
    write_picture(data, data_size, frame);
    _failed = _failed || _mp4.failed();
}

void movie_writer::write_picture(uint8_t* data, int size, int64_t frame) {
    mp4_video_format format;
    uint8_t* const end = data + size;
    uint8_t* picture = nullptr;
    bool key = false;
    for (uint8_t* nal = find_start_code(data, end); nal != end;) {
        uint8_t* payload = nal + START_CODE_SIZE;
        uint8_t* next = find_start_code(payload, end);
        const uint32_t payload_size = uint32_t(next - payload);
        const int type = payload_size ? payload[0] & 0x1f : 0;
        if (type == NAL_SEQUENCE_PARAMETERS) {
            format.sps.assign(payload, next);
        } else if (type == NAL_PICTURE_PARAMETERS) {
            format.pps.assign(payload, next);
        } else {
            picture = picture ? picture : nal;
            key = key || type == NAL_KEY_PICTURE;
            for (int i = 0; i < START_CODE_SIZE; ++i) {
                nal[i] = uint8_t(payload_size >> (24 - i * 8));
            }
        }
        nal = next;
    }
    if (!picture) {
        return;
    }

    if (!_mp4.started()) {
        format.width = _size.x;
        format.height = _size.y;
        format.ticks_per_second = uint32_t(_frames_per_second * TICKS_PER_FRAME);
        format.color_matrix = _hd_colors ? 1 : 6;
        if (!_mp4.begin(_file, format)) {
            _failed = true;
            return;
        }
    }
    _mp4.add_frame(picture, size_t(end - picture), frame * TICKS_PER_FRAME, key);
}

bool movie_writer::close(int64_t end_frame) {
    const bool finished = _mp4.finish(end_frame * TICKS_PER_FRAME) && !_failed;
    if (_file) {
        vfs::file_close_os(_file);
        _file = nullptr;
    }
    return finished;
}

#endif // GAME_HAS_VIDEO_RECORDING
