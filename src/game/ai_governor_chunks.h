#pragma once

#include <cstddef>

class io_buffer;

struct ai_governor_chunk {
    static constexpr const char* name = "ai_governor";
    static constexpr int size = 148;
    static void bind_data(io_buffer* iob);
    static void load_defaults();
};
