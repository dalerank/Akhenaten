#include "sandstone.h"
#include "grid/sandstone_chunks.h"

#include "grid/grid.h"
#include "grid/terrain.h"
#include "io/io_buffer.h"
#include "scenario/map.h"
#include "grid/point.h"

#include <vector>
#include <algorithm>
#include <cmath>


int map_get_sandstone(int grid_offset) {
    return grids().get(e_grid_id::sandstone).get(grid_offset);
}

void map_sandstone_deplete(int grid_offset, int amount) {
    int current = grids().get(e_grid_id::sandstone).get(grid_offset);
    if (current > 0) {
        int new_value = std::max(0, current - amount);
        grids().get(e_grid_id::sandstone).set(grid_offset, new_value);
    }
}

void map_sandstone_init() {
    grids()
      .get(e_grid_id::sandstone)
      .mark_near([](int grid_offset) { return map_terrain_is(grid_offset, TERRAIN_ROCK); }, 2, 65000);
}
