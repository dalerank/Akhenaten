#pragma once

#include "io/io_buffer.h"

// saves older than this grid carry no ore at all
struct stone_grid_chunk : optional_grid_chunk<stone_grid_chunk, e_grid_id::stone> {
    static constexpr const char* name = "stone_grid";
};
