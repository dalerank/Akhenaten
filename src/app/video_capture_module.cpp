#include "video_capture_module.h"

#include "app/capture_file.h"
#include "core/app_module.h"
#include "core/frame_hooks.h"
#include "core/log.h"
#include "core/script_native.h"
#include "core/xvalue.h"
#include "game/game_events.h"
#include "game/script_event.h"
#include "graphics/screen.h"
#include "io/movie_writer.h"
#include "platform/renderer.h"

#include <algorithm>
#include <array>
#include <chrono>
#include <condition_variable>
#include <memory>
#include <mutex>
#include <thread>
#include <vector>

#ifdef GAME_HAS_VIDEO_RECORDING

class video_recorder {
public:
    ~video_recorder() { finish_movie(); }

    bool active() const { return _movie != nullptr; }

    void start();
    void stop();
    void capture_frame();

private:
    static constexpr int FRAMES_PER_SECOND = 30;
    static constexpr int QUEUE_SIZE = 3;
    using steady_clock = std::chrono::steady_clock;
    using milliseconds_t = std::chrono::duration<double, std::milli>;

    struct frame_t {
        std::vector<color> pixels;
        vec2i size;
        int64_t number = 0;
    };

    int64_t current_frame() const;
    void encode_frames();
    bool finish_movie();

    std::unique_ptr<movie_writer> _movie;
    capture_file _target;
    steady_clock::time_point _start_time;
    int64_t _last_frame = -1;
    milliseconds_t _capture_time{};
    milliseconds_t _encode_time{};
    int64_t _dropped = 0;

    std::thread _encoder;
    std::mutex _mutex;
    std::condition_variable _wake;
    std::array<frame_t, QUEUE_SIZE> _frames;
    int64_t _queued = 0;
    int64_t _encoded = 0;
    bool _stopping = false;
    bool _failed = false;
};

int64_t video_recorder::current_frame() const {
    const auto elapsed = std::chrono::duration_cast<std::chrono::microseconds>(steady_clock::now() - _start_time);
    return int64_t(elapsed.count()) * FRAMES_PER_SECOND / 1000000;
}

void video_recorder::start() {
    if (active()) {
        return;
    }

    _target = capture_file::create("video-%Y-%m-%d-%H-%M-%S.mp4");
    const vec2i size = movie_writer::fit_size({screen_width(), screen_height()});
    auto movie = std::make_unique<movie_writer>();
    if (!movie->open(_target.file, size, FRAMES_PER_SECOND)) {
        _target.notify("#video_recording_failed");
        return;
    }

    _movie = std::move(movie);
    _start_time = steady_clock::now();
    _last_frame = -1;
    _capture_time = _encode_time = {};
    _dropped = _queued = _encoded = 0;
    _stopping = _failed = false;
    _encoder = std::thread([this] { encode_frames(); });
    logs::info("Video: recording %dx%d to %s", size.x, size.y, _target.path.c_str());
    _target.notify("#video_recording_started");
}

void video_recorder::encode_frames() {
    std::unique_lock<std::mutex> lock(_mutex);
    while (true) {
        _wake.wait(lock, [this] { return _stopping || _encoded != _queued; });
        if (_encoded == _queued) {
            return;
        }
        const frame_t& frame = _frames[_encoded % QUEUE_SIZE];
        lock.unlock();
        const auto begin = steady_clock::now();
        _movie->add_frame(frame.pixels.data(), frame.size, frame.number);
        const auto end = steady_clock::now();
        lock.lock();
        _encode_time += end - begin;
        _failed = _movie->failed();
        ++_encoded;
    }
}

void video_recorder::capture_frame() {
    if (!active()) {
        return;
    }
    const int64_t number = current_frame();
    if (number == _last_frame) {
        return;
    }
    _last_frame = number;

    bool failed = false;
    bool full = false;
    {
        std::lock_guard<std::mutex> lock(_mutex);
        failed = _failed;
        full = _queued - _encoded == QUEUE_SIZE;
    }
    if (failed) {
        stop();
        return;
    }
    if (full) {
        ++_dropped;
        return;
    }

    const auto begin = steady_clock::now();
    frame_t& frame = _frames[_queued % QUEUE_SIZE];
    frame.size = {screen_width(), screen_height()};
    frame.number = number;
    frame.pixels.resize(size_t(frame.size.x) * frame.size.y);
    if (!g_render.save_screen_buffer(frame.pixels.data(), 0, 0, frame.size.x, frame.size.y, frame.size.x)) {
        ++_dropped;
        return;
    }
    _capture_time += steady_clock::now() - begin;
    {
        std::lock_guard<std::mutex> lock(_mutex);
        ++_queued;
    }
    _wake.notify_one();
}

bool video_recorder::finish_movie() {
    if (!active()) {
        return false;
    }
    {
        std::lock_guard<std::mutex> lock(_mutex);
        _stopping = true;
    }
    _wake.notify_one();
    _encoder.join();
    const bool saved = _movie->close(current_frame() + 1);
    _movie.reset();
    _frames = {};
    return saved;
}

void video_recorder::stop() {
    if (!active()) {
        return;
    }
    const bool saved = finish_movie();
    const double frames = double(std::max<int64_t>(_encoded, 1));
    logs::info("Video: %s %s, %lld frames, %lld dropped, a frame took the game %.1f ms and the encoder %.1f ms",
      saved ? "saved" : "cannot write", _target.path.c_str(), (long long)_encoded, (long long)_dropped,
      _capture_time.count() / frames, _encode_time.count() / frames);
    _target.notify(saved ? "#video_recording_saved" : "#video_recording_failed");
}

static video_recorder& recorder() {
    return xvalue<video_recorder>::ref();
}

static bool __video_capture_available() {
    return true;
}

static bool __video_capture_active() {
    return recorder().active();
}

void ANK_REGISTER_APPLICATION_MODULE(register_video_capture_module) {
    events::subscribe_permanent([](event_video_capture_start) { recorder().start(); });
    events::subscribe_permanent([](event_video_capture_stop) { recorder().stop(); });
    events::subscribe_permanent([](event_game_exit_requested) { recorder().stop(); });
    events::subscribe_permanent([](event_video_capture_toggle) {
        if (recorder().active()) {
            recorder().stop();
        } else {
            recorder().start();
        }
    });
    frame_events().on_pre_present.add([] { recorder().capture_frame(); });
}

#else

static bool __video_capture_available() {
    return false;
}

static bool __video_capture_active() {
    return false;
}

#endif // GAME_HAS_VIDEO_RECORDING

ANK_FUNCTION(__video_capture_available)
ANK_FUNCTION(__video_capture_active)

ANK_SCRIPT_EVENT(event_video_capture_toggle, reserved)
