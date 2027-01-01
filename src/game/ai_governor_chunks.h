#pragma once

#include <cstddef>
#include <cstdint>

class io_buffer;

struct ai_governor_chunk {
    static constexpr const char* name = "ai_governor";
    static constexpr int size = 243;
    static constexpr uint8_t jobs_layout = 1;
    static constexpr uint8_t outposts_layout = 1;
    static void bind_data(io_buffer* iob);
    static void load_defaults();
};
