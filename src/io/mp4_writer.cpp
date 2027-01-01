#include "io/mp4_writer.h"

#include <algorithm>
#include <cstring>

namespace {

    constexpr uint32_t MOVIE_TICKS_PER_SECOND = 1000;
    constexpr uint32_t SAMPLE_KEY = 0x02000000;
    constexpr uint32_t SAMPLE_DEPENDENT = 0x01010000;
    constexpr int INDEX_PLACEHOLDER_SIZE = 16;

    using bytes_t = std::vector<uint8_t>;

    void put(bytes_t& out, uint64_t value, int size) {
        for (int shift = (size - 1) * 8; shift >= 0; shift -= 8) {
            out.push_back(uint8_t(value >> shift));
        }
    }

    void put16(bytes_t& out, uint32_t value) {
        put(out, value, 2);
    }

    void put32(bytes_t& out, uint32_t value) {
        put(out, value, 4);
    }

    void put64(bytes_t& out, uint64_t value) {
        put(out, value, 8);
    }

    void put_zeros(bytes_t& out, size_t count) {
        out.insert(out.end(), count, 0);
    }

    void put_text(bytes_t& out, const char* text) {
        out.insert(out.end(), text, text + strlen(text));
    }

    void put_bytes(bytes_t& out, const bytes_t& bytes) {
        out.insert(out.end(), bytes.begin(), bytes.end());
    }

    void put_matrix(bytes_t& out) {
        for (uint32_t value : {0x10000u, 0u, 0u, 0u, 0x10000u, 0u, 0u, 0u, 0x40000000u}) {
            put32(out, value);
        }
    }

    void patch32(bytes_t& out, size_t at, uint32_t value) {
        for (int i = 0; i < 4; ++i) {
            out[at + i] = uint8_t(value >> (24 - i * 8));
        }
    }

    class box_t {
    public:
        box_t(bytes_t& out, const char* type) : _out(out), _start(out.size()) {
            put32(_out, 0);
            put_text(_out, type);
        }
        box_t(bytes_t& out, const char* type, int version, uint32_t flags) : box_t(out, type) {
            put32(_out, uint32_t(version) << 24 | flags);
        }
        box_t(const box_t&) = delete;
        box_t& operator=(const box_t&) = delete;
        ~box_t() { patch32(_out, _start, uint32_t(_out.size() - _start)); }

    private:
        bytes_t& _out;
        size_t _start;
    };

} // namespace

void mp4_writer::write(const bytes_t& bytes) {
    if (_failed) {
        return;
    }
    _failed = fwrite(bytes.data(), 1, bytes.size(), _file) != bytes.size();
    _position += bytes.size();
}

void mp4_writer::add_sample_description(bytes_t& out) const {
    box_t stsd(out, "stsd", 0, 0);
    put32(out, 1);
    box_t avc1(out, "avc1");
    put_zeros(out, 6);
    put16(out, 1);
    put_zeros(out, 16);
    put16(out, _format.width);
    put16(out, _format.height);
    put32(out, 72 << 16);
    put32(out, 72 << 16);
    put32(out, 0);
    put16(out, 1);
    put_zeros(out, 32);
    put16(out, 24);
    put16(out, 0xffff);
    {
        box_t avcc(out, "avcC");
        out.push_back(1);
        out.insert(out.end(), _format.sps.begin() + 1, _format.sps.begin() + 4);
        out.push_back(0xff);
        out.push_back(0xe1);
        put16(out, uint32_t(_format.sps.size()));
        put_bytes(out, _format.sps);
        out.push_back(1);
        put16(out, uint32_t(_format.pps.size()));
        put_bytes(out, _format.pps);
    }
    {
        box_t colr(out, "colr");
        put_text(out, "nclx");
        put16(out, 1);
        put16(out, 1);
        put16(out, _format.color_matrix);
        out.push_back(0);
    }
}

void mp4_writer::add_sample_tables(bytes_t& out) const {
    {
        box_t stts(out, "stts", 0, 0);
        put32(out, uint32_t(_durations.size()));
        for (const duration_run_t& run : _durations) {
            put32(out, run.samples);
            put32(out, run.duration);
        }
    }
    if (!_keys.empty()) {
        box_t stss(out, "stss", 0, 0);
        put32(out, uint32_t(_keys.size()));
        for (uint32_t sample : _keys) {
            put32(out, sample);
        }
    }
    {
        box_t stsc(out, "stsc", 0, 0);
        const size_t count_at = out.size();
        put32(out, 0);
        uint32_t entries = 0;
        for (size_t i = 0; i < _chunks.size(); ++i) {
            if (i == 0 || _chunks[i].samples != _chunks[i - 1].samples) {
                put32(out, uint32_t(i + 1));
                put32(out, _chunks[i].samples);
                put32(out, 1);
                ++entries;
            }
        }
        patch32(out, count_at, entries);
    }
    {
        box_t stsz(out, "stsz", 0, 0);
        put32(out, 0);
        put32(out, uint32_t(_sizes.size()));
        for (uint32_t size : _sizes) {
            put32(out, size);
        }
    }
    {
        box_t co64(out, "co64", 0, 0);
        put32(out, uint32_t(_chunks.size()));
        for (const chunk_t& chunk : _chunks) {
            put64(out, chunk.offset);
        }
    }
}

void mp4_writer::add_movie_box(bytes_t& out, uint64_t duration, bool fragmented) const {
    const uint32_t movie_duration = uint32_t(duration * MOVIE_TICKS_PER_SECOND / _format.ticks_per_second);

    box_t moov(out, "moov");
    {
        box_t mvhd(out, "mvhd", 0, 0);
        put_zeros(out, 8);
        put32(out, MOVIE_TICKS_PER_SECOND);
        put32(out, movie_duration);
        put32(out, 0x10000);
        put16(out, 0x100);
        put_zeros(out, 10);
        put_matrix(out);
        put_zeros(out, 24);
        put32(out, 2);
    }
    {
        box_t trak(out, "trak");
        {
            box_t tkhd(out, "tkhd", 0, 3);
            put_zeros(out, 8);
            put32(out, 1);
            put32(out, 0);
            put32(out, movie_duration);
            put_zeros(out, 16);
            put_matrix(out);
            put32(out, uint32_t(_format.width) << 16);
            put32(out, uint32_t(_format.height) << 16);
        }
        box_t mdia(out, "mdia");
        {
            box_t mdhd(out, "mdhd", 1, 0);
            put_zeros(out, 16);
            put32(out, _format.ticks_per_second);
            put64(out, duration);
            put16(out, 0x55c4);
            put16(out, 0);
        }
        {
            box_t hdlr(out, "hdlr", 0, 0);
            put32(out, 0);
            put_text(out, "vide");
            put_zeros(out, 12);
            put_text(out, "VideoHandler");
            out.push_back(0);
        }
        box_t minf(out, "minf");
        {
            box_t vmhd(out, "vmhd", 0, 1);
            put_zeros(out, 8);
        }
        {
            box_t dinf(out, "dinf");
            box_t dref(out, "dref", 0, 0);
            put32(out, 1);
            box_t url(out, "url ", 0, 1);
        }
        box_t stbl(out, "stbl");
        add_sample_description(out);
        add_sample_tables(out);
    }
    if (fragmented) {
        box_t mvex(out, "mvex");
        box_t trex(out, "trex", 0, 0);
        put32(out, 1);
        put32(out, 1);
        put_zeros(out, 12);
    }
}

bool mp4_writer::begin(FILE* file, const mp4_video_format& format) {
    if (!file || format.sps.size() < 4 || format.pps.empty() || !format.ticks_per_second) {
        return false;
    }
    _file = file;
    _format = format;

    bytes_t out;
    {
        box_t ftyp(out, "ftyp");
        put_text(out, "isom");
        put32(out, 0x200);
        put_text(out, "isomiso5iso2avc1mp41");
    }
    _header_end = out.size();
    {
        box_t placeholder(out, "free");
        put_zeros(out, INDEX_PLACEHOLDER_SIZE - 8);
    }
    add_movie_box(out, 0, true);
    write(out);
    return !_failed;
}

void mp4_writer::write_fragment() {
    if (_fragment.empty()) {
        return;
    }

    bytes_t out;
    size_t data_offset_at = 0;
    {
        box_t moof(out, "moof");
        {
            box_t mfhd(out, "mfhd", 0, 0);
            put32(out, ++_fragment_number);
        }
        box_t traf(out, "traf");
        {
            box_t tfhd(out, "tfhd", 0, 0x020000);
            put32(out, 1);
        }
        {
            box_t tfdt(out, "tfdt", 1, 0);
            put64(out, uint64_t(_fragment_time));
        }
        box_t trun(out, "trun", 0, 0x000701);
        put32(out, uint32_t(_fragment.size()));
        data_offset_at = out.size();
        put32(out, 0);
        for (const sample_t& sample : _fragment) {
            put32(out, sample.duration);
            put32(out, sample.size);
            put32(out, sample.key ? SAMPLE_KEY : SAMPLE_DEPENDENT);
        }
    }
    patch32(out, data_offset_at, uint32_t(out.size() + 8));
    put32(out, uint32_t(_fragment_data.size() + 8));
    put_text(out, "mdat");

    write(out);
    _chunks.push_back({_position, uint32_t(_fragment.size())});
    write(_fragment_data);
    _failed = _failed || fflush(_file) != 0;

    for (const sample_t& sample : _fragment) {
        _sizes.push_back(sample.size);
        if (sample.key) {
            _keys.push_back(uint32_t(_sizes.size()));
        }
        if (_durations.empty() || _durations.back().duration != sample.duration) {
            _durations.push_back({0, sample.duration});
        }
        ++_durations.back().samples;
    }
    _fragment.clear();
    _fragment_data.clear();
}

void mp4_writer::add_frame(const uint8_t* data, size_t size, int64_t time, bool key) {
    if (!_file || _failed) {
        return;
    }
    if (!_fragment.empty()) {
        _fragment.back().duration = uint32_t(std::max<int64_t>(time - _last_time, 1));
        if (time - _fragment_time >= int64_t(_format.ticks_per_second)) {
            write_fragment();
        }
    }
    if (_fragment.empty()) {
        _fragment_time = time;
    }
    _fragment.push_back({uint32_t(size), 1, key});
    _fragment_data.insert(_fragment_data.end(), data, data + size);
    _last_time = time;
}

bool mp4_writer::finish(int64_t end_time) {
    if (!_file) {
        return false;
    }
    if (!_fragment.empty()) {
        _fragment.back().duration = uint32_t(std::max<int64_t>(end_time - _last_time, 1));
        write_fragment();
    }

    const uint64_t index_start = _position;
    uint64_t duration = 0;
    for (const duration_run_t& run : _durations) {
        duration += uint64_t(run.samples) * run.duration;
    }
    bytes_t index;
    add_movie_box(index, duration, false);
    write(index);
    _failed = _failed || fflush(_file) != 0;

    bytes_t whole_data;
    put32(whole_data, 1);
    put_text(whole_data, "mdat");
    put64(whole_data, index_start - _header_end);
    if (!_failed && fseek(_file, long(_header_end), SEEK_SET) == 0) {
        write(whole_data);
        _failed = _failed || fflush(_file) != 0;
    } else {
        _failed = true;
    }
    _file = nullptr;
    return !_failed;
}
