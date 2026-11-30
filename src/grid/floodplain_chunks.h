#pragma once

#include "io/io_buffer.h"

struct soil_fertility_grid_chunk : grid_chunk<soil_fertility_grid_chunk, e_grid_id::soil_fertility> {
    static constexpr const char* name = "soil_fertility_grid";
};

struct terrain_floodplain_growth_chunk : grid_chunk<terrain_floodplain_growth_chunk, e_grid_id::floodplain_growth> {
    static constexpr const char* name = "terrain_floodplain_growth";
};
