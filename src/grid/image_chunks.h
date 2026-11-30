#pragma once

#include "io/io_buffer.h"

struct image_grid_chunk : grid_chunk<image_grid_chunk, e_grid_id::image> {
    static constexpr const char* name = "image_grid";
};
