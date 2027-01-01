#pragma once

#include "core/color.h"
#include "core/vec2i.h"
#include "io/mp4_writer.h"

#include <cstdint>
#include <cstdio>
#include <vector>

class movie_writer {
public:
    movie_writer() = default;
    movie_writer(const movie_writer&) = delete;
    movie_writer& operator=(const movie_writer&) = delete;
    ~movie_writer();

    static vec2i fit_size(vec2i source);

    bool open(FILE* file, vec2i size, int frames_per_second);
    void add_frame(const color* pixels, vec2i size, int64_t frame);
    bool close(int64_t end_frame);

    bool failed() const { return _failed; }

private:
    struct alignas(16) memory_block_t {
        uint8_t bytes[16];
    };
    using memory_t = std::vector<memory_block_t>;

    const color* fit_picture(const color* pixels, vec2i size);
    void convert_picture(const color* pixels);
    void write_picture(uint8_t* data, int size, int64_t frame);

    FILE* _file = nullptr;
    bool _failed = false;
    vec2i _size;
    int _frames_per_second = 0;
    bool _hd_colors = false;

    memory_t _encoder;
    memory_t _scratch;
    memory_t _planes;
    uint8_t* _plane[3] = {};
    int _stride[3] = {};

    vec2i _fitted_from;
    std::vector<int> _fit_x;
    std::vector<color> _fitted;

    mp4_writer _mp4;
};
