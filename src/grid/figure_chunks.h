#pragma once

#include "io/io_buffer.h"

struct figure_grid_chunk : grid_chunk<figure_grid_chunk, e_grid_id::figure> {
    static constexpr const char* name = "figure_grid";
};
