#pragma once

#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <vector>

struct mp4_video_format {
    int width = 0;
    int height = 0;
    uint32_t ticks_per_second = 0;
    uint16_t color_matrix = 1;
    std::vector<uint8_t> sps;
    std::vector<uint8_t> pps;
};

class mp4_writer {
public:
    bool begin(FILE* file, const mp4_video_format& format);
    void add_frame(const uint8_t* data, size_t size, int64_t time, bool key);
    bool finish(int64_t end_time);

    bool started() const { return _file != nullptr; }
    bool failed() const { return _failed; }

private:
    struct sample_t {
        uint32_t size;
        uint32_t duration;
        bool key;
    };
    struct chunk_t {
        uint64_t offset;
        uint32_t samples;
    };
    struct duration_run_t {
        uint32_t samples;
        uint32_t duration;
    };

    void write(const std::vector<uint8_t>& bytes);
    void write_fragment();
    void add_movie_box(std::vector<uint8_t>& out, uint64_t duration, bool fragmented) const;
    void add_sample_tables(std::vector<uint8_t>& out) const;
    void add_sample_description(std::vector<uint8_t>& out) const;

    FILE* _file = nullptr;
    bool _failed = false;
    mp4_video_format _format;
    uint64_t _position = 0;
    uint64_t _header_end = 0;

    int64_t _last_time = 0;
    int64_t _fragment_time = 0;
    uint32_t _fragment_number = 0;
    std::vector<sample_t> _fragment;
    std::vector<uint8_t> _fragment_data;

    std::vector<uint32_t> _sizes;
    std::vector<uint32_t> _keys;
    std::vector<chunk_t> _chunks;
    std::vector<duration_run_t> _durations;
};
