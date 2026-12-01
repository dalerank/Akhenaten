#pragma once

#include "grid/point.h"

// Map extents within the fixed-size grid, plus its entry/exit and river points. The instance lives in
// scenario().map (saved with the scenario), so the accessor is defined in scenario/map.cpp.
struct map_data_t {
    int width = -1;
    int height = -1;
    int start_offset = -1;
    int border_size = -1;
    tile2i entry_point;
    tile2i exit_point;
    tile2i river_entry_point;
    tile2i river_exit_point;
};

const map_data_t* scenario_map_data();
