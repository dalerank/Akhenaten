#pragma once

#include "building/building.h"
#include "grid/image_context.h"

struct event_building_update_walls { tile2i tile; int size; };

class building_mud_wall : public building_impl {
public:
    BUILDING_METAINFO(BUILDING_MUD_WALL, building_mud_wall, building_impl)

    static void set_image(tile2i tile, e_building_type paint_fallback = BUILDING_NONE);
    static void update_all_walls();
    static void update_area_walls(tile2i tile, int size, e_building_type paint_fallback = BUILDING_NONE);

    static terrain_image get_terrain_image(tile2i tile);
};
