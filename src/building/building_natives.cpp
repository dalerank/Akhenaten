#include "building/building.h"
#include "building_static_params.h"
#include "building_model.h"
#include "building_planer_renderer.h"
#include "building/building_industry.h"

#include "building/building_entertainment.h"
#include "building/building_farm.h"
#include "building/building_roadblock.h"
#include "building/building_industry.h"
#include "building/building_storage_yard.h"
#include "city/city_buildings.h"
#include "grid/building.h"
#include "grid/road_access.h"
#include "grid/water.h"
#include "core/bstring.h"
#include "core/log.h"
#include "core/object_property.h"
#include "core/profiler.h"
#include "figure/figure.h"
#include "core/direction.h"
#include "core/script_native.h"

#include <cstdio>
#include <cstring>
#include <memory>

#include "core/hvector.h"
#include "game/game_events.h"

bool __building_is_valid(int bid) {
    building* b = building_get(bid);
    return b && b->is_valid();
}
ANK_FUNCTION(__building_is_valid)

int __building_first_material_stored(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return 0;
    }
    const e_resource resource = b->input.resource;
    if (resource == RESOURCE_NONE) {
        return 0;
    }
    return b->stored_amount(resource);
}
ANK_FUNCTION(__building_first_material_stored)

int __building_get_figure_id(int bid, int index) {
    return building_get(bid)->get_figure(index)->id;
}
ANK_FUNCTION(__building_get_figure_id)

tile2i __building_tile(int bid) {
    building* b = building_get(bid);
    return b->tile;
}
ANK_FUNCTION(__building_tile)

tile2i __building_water_access_tile(int bid, int index) {
    building* b = building_get(bid);
    if (!b || !b->is_valid() || index < 0 || index > 1) {
        return tile2i::invalid;
    }
    const water_access_tiles tiles = b->dcast()->get_water_access_tiles();
    return index == 0 ? tiles.point_a : tiles.point_b;
}
ANK_FUNCTION(__building_water_access_tile)

tile2i __building_water_output_tile(int bid, int index) {
    building* b = building_get(bid);
    if (!b || !b->is_valid() || index < 0 || index > 1) {
        return tile2i::invalid;
    }
    const water_access_tiles tiles = b->dcast()->get_water_output_tiles();
    return index == 0 ? tiles.point_a : tiles.point_b;
}
ANK_FUNCTION(__building_water_output_tile)

void __building_highlight_waypoints(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return;
    }
    b->dcast()->highlight_waypoints();
}
ANK_FUNCTION(__building_highlight_waypoints)

xstring __building_display_name(int bid) {
    building* b = building_get(bid);
    if (!b || !b->is_valid()) {
        return {};
    }
    return b->cls_name();
}
ANK_FUNCTION(__building_display_name)

pcstr __building_static_text(int type, pcstr field) {
    const auto& params = building_static_params::get((e_building_type)type);
    if (!strcmp(field, "build_menu_text")) {
        return params.build_menu_text.c_str();
    }
    if (!strcmp(field, "info_title_id")) {
        return params.info_title_id.c_str();
    }
    return "";
}
ANK_FUNCTION(__building_static_text)

pcstr __building_static_config_name(int type) {
    return building_static_params::get((e_building_type)type).name;
}
ANK_FUNCTION(__building_static_config_name)

bool __building_has_das_config(int type) {
    return type > BUILDING_NONE && type < BUILDING_MAX && building_static_params::has_das_config((e_building_type)type);
}
ANK_FUNCTION(__building_has_das_config)

bool __map_road_within_radius(tile2i tile, int size, int radius) {
    return map_closest_road_within_radius(tile, size, radius).valid();
}
ANK_FUNCTION(__map_road_within_radius)
