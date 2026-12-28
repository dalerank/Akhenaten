#include "building_water_lift.h"

#include "grid/water.h"
#include "io/io_buffer.h"

BUILDING_RUNTIME_DATA_IMPL(building_water_lift)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_water_lift);

void building_water_lift::bind_dynamic(io_buffer* iob) {
    auto &d = runtime_data();

    iob->bind____skip(72);
    iob->bind(BIND_SIGNATURE_UINT32, &d.input_tiles[0]);
    iob->bind(BIND_SIGNATURE_UINT32, &d.input_tiles[1]);
    iob->bind(BIND_SIGNATURE_UINT32, &d.output_tiles[0]);
    iob->bind(BIND_SIGNATURE_UINT32, &d.output_tiles[1]);
    iob->bind____skip(1);
}

water_access_tiles building_water_lift::get_water_access_tiles() const {
    const auto &d = runtime_data();
    return { tile2i(d.input_tiles[0]), tile2i(d.input_tiles[1]) };
}

water_access_tiles building_water_lift::get_water_output_tiles() const {
    const auto &d = runtime_data();
    return { tile2i(d.output_tiles[0]), tile2i(d.output_tiles[1]) };
}

void building_water_lift::update_inout_tiles() {
    water_access_tiles intiles = map_water_get_access_points(base, get_orientation(), 1);

    auto &d = runtime_data();
    d.input_tiles[0] = intiles.point_a.grid_offset();
    d.input_tiles[1] = intiles.point_b.grid_offset();

    int invert_orientation = get_orientation();
    if (invert_orientation == 0 || invert_orientation == 2) {
        invert_orientation = (invert_orientation == 0) ? 2 : 0;
    } else {
        invert_orientation = (invert_orientation == 1) ? 3 : 1;
    }
    water_access_tiles uottiles = map_water_get_access_points(base, invert_orientation, 1);

    d.output_tiles[0] = uottiles.point_a.grid_offset();
    d.output_tiles[1] = uottiles.point_b.grid_offset();
}
