#pragma once

#include <cstddef>

class io_buffer;

struct buildings_chunk {
    static constexpr const char* name = "buildings";
    static constexpr int layout_version = 205;
    static void bind_data(io_buffer* iob);
    static void load_layout(io_buffer* iob, int file_version);
};
