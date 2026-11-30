#pragma once

#include "io/io_buffer.h"

struct copper_grid_chunk : optional_grid_chunk<copper_grid_chunk, e_grid_id::copper> {
    static constexpr const char* name = "copper_grid";
};
