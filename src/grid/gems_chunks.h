#pragma once

#include "io/io_buffer.h"

struct gems_grid_chunk : optional_grid_chunk<gems_grid_chunk, e_grid_id::gems> {
    static constexpr const char* name = "gems_grid";
};
