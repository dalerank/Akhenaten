#pragma once

#include <cstddef>

class io_buffer;

struct city_finance_chunk {
    static constexpr const char* name = "city_finance";
    static constexpr int layout_version = 204;
    static constexpr int size = 197;
    static void bind_data(io_buffer* iob);
    static void load_layout(io_buffer* iob, int file_version);
};
