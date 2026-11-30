#pragma once

#include "io/io_buffer.h"

// saves older than this grid carry no ore at all
struct limestone_grid_chunk : optional_grid_chunk<limestone_grid_chunk, e_grid_id::limestone> {
    static constexpr const char* name = "limestone_grid";
};
