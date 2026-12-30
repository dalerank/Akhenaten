#include "building_fishing_wharf.h"

#include "grid/water.h"
#include "io/io_buffer.h"
#include "core/config_registry.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_fishing_wharf);

water_access_tiles building_fishing_wharf::get_water_access_tiles() const {
    tile2i dock;
    if (!map_water_tile_next_to(tile(), size(), dock)) {
        return {};
    }
    return {dock, dock};
}

void building_fishing_wharf::bind_dynamic(io_buffer* iob) {
    building_wharf::bind_dynamic(iob);

    auto& d = runtime_data();
    iob->bind(BIND_SIGNATURE_UINT8, &d.fish_caught);
    iob->bind(BIND_SIGNATURE_UINT8, &d.no_fishing_points_warning_shown);
    iob->bind(BIND_SIGNATURE_UINT8, &d.boat_spawn_delay);
}
