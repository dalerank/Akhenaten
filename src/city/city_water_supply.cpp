#include "city/city.h"
#include "city/buildings.h"
#include "city/city_buildings.h"

#include "core/profiler.h"
#include "grid/water.h"
#include "grid/terrain.h"
#include "grid/canals.h"
#include "city/city_floods.h"
#include "das/das_vm.h"
#include "grid/floodplain.h"

#include <algorithm>

static void fill_canal_at(int /*is_flooding*/, int grid_offset, int /*row*/) {
    if (map_terrain_is(grid_offset, TERRAIN_CANAL) && !map_canal_is_filled(grid_offset)) {
        map_canal_fill_from_offset(tile2i(grid_offset));
    }
}

// OG floods_fill_canals. OG flood list L is floodplain row 29 - L here; progress 30 (no flood) falls back
// to the shore row, so a canal on the shore row is wet all year.
static void fill_canals_from_flood() {
    const int progress = std::clamp(floods().flood_progress, 0, MAX_FLOODPLAIN_ROWS);
    const int front_list = std::min(progress, MAX_FLOODPLAIN_ROWS - 1);
    foreach_floodplain_row(0, MAX_FLOODPLAIN_ROWS - 1 - front_list, fill_canal_at);
    for (int i = 1; i <= 2; i++) {
        if (progress + i >= MAX_FLOODPLAIN_ROWS) {
            continue;
        }
        foreach_floodplain_row(0, MAX_FLOODPLAIN_ROWS - 1 - (progress + i), fill_canal_at);
    }
}

// OG map_water_supply_update_reservoir_fountain, canal and lift half; every canal is recomputed from dry.
void city_buildings_t::update_water_supply() {
    OZZY_PROFILER_FUNCTION();

    map_canals_reset_water_supply();
    das_vm().script_call("find_water_for_lifts");
    fill_canals_from_flood();
    das_vm().script_call("pump_water_lifts");
}
