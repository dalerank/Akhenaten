#include "building_festival_square.h"

#include "io/io_buffer.h"
#include "core/config_registry.h"

BUILDING_RUNTIME_DATA_IMPL(building_festival_square)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_festival_square);

bool building_festival_square::target_route_tile_blocked(int grid_offset) const {
    return false;
}

void building_festival_square::bind_dynamic(io_buffer* iob) {
    auto &d = runtime_data();

    iob->bind(BIND_SIGNATURE_UINT8, &d.num_shows);
    iob->bind(BIND_SIGNATURE_UINT8, &d.juggler_visited);
    iob->bind(BIND_SIGNATURE_UINT8, &d.musician_visited);
    iob->bind(BIND_SIGNATURE_UINT8, &d.dancer_visited);
    iob->bind(BIND_SIGNATURE_UINT32, &d.booth_corner_grid_offset);
}
