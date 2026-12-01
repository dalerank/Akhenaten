#include "copper.h"
#include "grid/copper_chunks.h"

#include "core/log.h"
#include "dev/debug.h"
#include "grid/grid.h"
#include "grid/terrain.h"
#include "io/io_buffer.h"
#include "scenario/map.h"
#include "grid/point.h"

#include <vector>
#include <algorithm>
#include <cmath>


int map_get_copper(int grid_offset) {
    return grids().get(e_grid_id::copper).get(grid_offset);
}

void map_copper_deplete(int grid_offset, int amount) {
    int current = grids().get(e_grid_id::copper).get(grid_offset);
    if (current > 0) {
        int new_value = std::max(0, current - amount);
        grids().get(e_grid_id::copper).set(grid_offset, new_value);
    }
}

declare_console_command_p(recalc_copper) {
    map_copper_init();
    logs::info("copper map recalculated");
}

void map_copper_init() {
    grids()
      .get(e_grid_id::copper)
      .mark_near([](int grid_offset) { return map_terrain_is(grid_offset, TERRAIN_ORE); }, 2, 65000);
}
