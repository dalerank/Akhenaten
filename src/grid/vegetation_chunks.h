#pragma once

#include "io/io_buffer.h"

struct vegetation_growth_chunk : grid_chunk<vegetation_growth_chunk, e_grid_id::vegetation_growth> {
    static constexpr const char* name = "vegetation_growth";
};
