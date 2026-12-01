#include "granite.h"
#include "grid/granite_chunks.h"

#include "grid/grid.h"
#include "grid/terrain.h"
#include "io/io_buffer.h"
#include "scenario/map.h"
#include "grid/point.h"

#include <vector>
#include <algorithm>
#include <cmath>


int map_get_granite(int grid_offset) {
    return grids().get(e_grid_id::granite).get(grid_offset);
}

void map_granite_deplete(int grid_offset, int amount) {
    int current = grids().get(e_grid_id::granite).get(grid_offset);
    if (current > 0) {
        int new_value = std::max(0, current - amount);
        grids().get(e_grid_id::granite).set(grid_offset, new_value);
    }
}

void map_granite_init() {
    grids()
      .get(e_grid_id::granite)
      .mark_near([](int grid_offset) { return map_terrain_is(grid_offset, TERRAIN_ROCK); }, 2, 65000);
}
