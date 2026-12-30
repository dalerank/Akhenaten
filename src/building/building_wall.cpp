#include "building_wall.h"
#include "grid/orientation.h"

#include "grid/terrain.h"
#include "grid/property.h"
#include "grid/tiles.h"
#include "grid/image.h"
#include "grid/building.h"
#include "grid/wall_material.h"
#include "game/game_events.h"
#include "core/config_registry.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_mud_wall);

void ANK_PERMANENT_CALLBACK(event_building_update_walls, ev) {
    building_mud_wall::update_area_walls( ev.tile, ev.size );
}

void building_mud_wall::update_all_walls() {
    map_tiles_foreach_map_tile([](tile2i t) { set_image(t); });
}

void building_mud_wall::update_area_walls(tile2i tile, int size, e_building_type paint_fallback) {
    tile2i start = tile.shifted(-1, -1);
    tile2i end = tile.shifted(size, size);
    map_tiles_foreach_region_tile_ex(start, end, [paint_fallback](tile2i t) { set_image(t, paint_fallback); });
}

terrain_image building_mud_wall::get_terrain_image(tile2i tile) {
    std::array<int, MAP_IMAGE_MAX_TILES> tiles;

    map_image_context_fill_matches(tile, TERRAIN_WALL, {0, 1}, tiles);

    terrain_image timg = map_image_context_get_terrain_image(CONTEXT_WALL, tiles);
    return timg;
}

void building_mud_wall::set_image(tile2i tile, e_building_type paint_fallback) {
    const bool is_wall = map_terrain_is(tile, TERRAIN_WALL);
    const bool is_building = map_terrain_is(tile, TERRAIN_BUILDING);
    if (!is_wall || is_building) {
        return;
    }

    terrain_image img = get_terrain_image(tile);
    if (!img.is_valid) {
        return;
    }

    const e_wall_material material = map_wall_material_at(tile);
    e_building_type wall_type = wall_building_type_from_material(material);
    if (material == WALL_MATERIAL_NONE && paint_fallback != BUILDING_NONE) {
        wall_type = paint_fallback;
    }

    const int id = building_static_params::get(wall_type).base_img();
    const int img_id = id + img.group_offset + img.item_offset;
    map_image_set(tile, img_id);
    map_property_set_multi_tile_size(tile.grid_offset(), 1);
    map_property_mark_draw_tile(tile);

    const terrain_image gate_img = map_image_context_get_wall_gatehouse(tile);
    if (gate_img.is_valid) {
        map_image_set(tile, id + gate_img.group_offset + gate_img.item_offset);
    }
}
