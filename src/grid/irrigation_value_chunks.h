#pragma once

#include "io/io_buffer.h"

// recomputed from water sources when the grid is absent
struct irrigation_value_grid_chunk : optional_grid_chunk<irrigation_value_grid_chunk, e_grid_id::irrigation_value> {
    static constexpr const char* name = "irrigation_value_grid";
};
