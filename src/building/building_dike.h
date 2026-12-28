#pragma once

#include "building/building.h"
#include "grid/image_context.h"

class building_dike : public building_impl {
public:
    BUILDING_METAINFO(BUILDING_DIKE, building_dike, building_impl)

    static bool set_dike(tile2i tile);
    static bool can_place_on_tile(tile2i tile);
    static void set_image(tile2i tile);
    static void update_area_dikes(tile2i tile, int size);
    static terrain_image get_terrain_image(tile2i tile);
};
