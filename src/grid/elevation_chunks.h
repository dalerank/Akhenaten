#pragma once

#include "io/io_buffer.h"

struct elevation_grid_chunk : grid_chunk<elevation_grid_chunk, e_grid_id::elevation> {
    static constexpr const char* name = "elevation_grid";
};
