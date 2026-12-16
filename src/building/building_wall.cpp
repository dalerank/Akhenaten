#include "building_wall.h"
#include "grid/orientation.h"

#include "game/undo.h"
#include "grid/terrain.h"
#include "grid/property.h"
#include "grid/tiles.h"
#include "grid/image.h"
#include "grid/building.h"
#include "grid/figure.h"
#include "grid/wall_material.h"
#include "grid/routing/routing.h"
#include "game/game_events.h"
#include "js/js_register.h"
#include "city/city_animals.h"
#include "city/city_fog_of_war.h"

#include <algorithm>
#include <cstdlib>

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_mud_wall);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_brick_wall);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_wall);

void ANK_PERMANENT_CALLBACK(event_building_update_walls, ev) {
    building_mud_wall::update_area_walls( ev.tile, ev.size );
}

grid_area building_mud_wall::drag_area(tile2i start, tile2i end) {
    const int dx = end.x() - start.x();
    const int dy = end.y() - start.y();
    if (std::abs(dx) > std::abs(dy)) {
        end = tile2i(end.x(), start.y() + std::clamp(dy, -1, 1));
    } else {
        end = tile2i(start.x() + std::clamp(dx, -1, 1), end.y());
    }
    return map_grid_get_area(start, end);
}

bool building_mud_wall::can_place_on_tile(tile2i tile) {
    constexpr uint32_t blocked_terrain = TERRAIN_TREE | TERRAIN_ROCK | TERRAIN_WATER | TERRAIN_BUILDING | TERRAIN_SHRUB
                                         | TERRAIN_GARDEN | TERRAIN_ROAD | TERRAIN_CANAL | TERRAIN_ELEVATION
                                         | TERRAIN_ACCESS_RAMP | TERRAIN_RUBBLE | TERRAIN_FLOODPLAIN | TERRAIN_MARSHLAND
                                         | TERRAIN_DIKE | TERRAIN_ORE | TERRAIN_DUNE | TERRAIN_DEEPWATER
                                         | TERRAIN_ROCK_NEAR_MONUMENT;

    return map_grid_is_inside(tile, 1) && !map_terrain_is(tile, blocked_terrain) && !map_has_figure_at(tile)
           && !city_animals().breeding_ground_at(tile, 1) && city_fog_of_war().is_explored(tile);
}

int building_mud_wall::place_wall(bool measure_only, tile2i start, tile2i end, e_building_type wall_type) {
    game_undo_restore_map(0);

    const grid_area area = drag_area(start, end);
    int items = 0;
    for (int y = area.tmin_y; y <= area.tmax_y; y++) {
        for (int x = area.tmin_x; x <= area.tmax_x; x++) {
            const tile2i tile(x, y);
            if (can_place_on_tile(tile) && set_wall(tile, wall_type, !measure_only)) {
                items++;
            }
        }
    }
    map_tiles_update_region_empty_land(false, tile2i(area.tmin_x - 4, area.tmin_y - 4),
      tile2i(area.tmax_x + 4, area.tmax_y + 4));

    if (items > 0 && !measure_only) {
        routing().update_land();
        routing().update_walls();
    }

    return items;
}

void building_mud_wall::update_all_walls() {
    map_tiles_foreach_map_tile(building_mud_wall::set_image);
}

void building_mud_wall::update_area_walls(tile2i tile, int size) {
    tile2i start = tile.shifted(-1, -1);
    tile2i end = tile.shifted(size, size);
    map_tiles_foreach_region_tile_ex(start, end, [](tile2i t) { building_mud_wall::set_image(t); });
}

terrain_image building_mud_wall::get_terrain_image(tile2i tile) {
    std::array<int, MAP_IMAGE_MAX_TILES> tiles;

    map_image_context_fill_matches(tile, TERRAIN_WALL, {0, 1}, tiles);

    terrain_image timg = map_image_context_get_terrain_image(CONTEXT_WALL, tiles);
    return timg;
}

void building_mud_wall::set_image(tile2i tile) {
    set_image(tile, BUILDING_NONE);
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

bool building_mud_wall::set_wall(tile2i tile, e_building_type wall_type, bool write_material) {
    int grid_offset = tile.grid_offset();
    bool tile_set = false;

    if (!map_terrain_is(grid_offset, TERRAIN_WALL)) {
        tile_set = true;
    }

    map_terrain_add(grid_offset, TERRAIN_WALL);
    map_property_clear_constructing(grid_offset);

    if (write_material) {
        const e_wall_material existing = map_wall_material_at(grid_offset);
        const e_wall_material wanted = wall_material_from_building_type(wall_type);
        // New wall tile, empty material, or same material → write.
        // Existing wall with a different known material → no-op (no free upgrade).
        if (tile_set || existing == WALL_MATERIAL_NONE || existing == wanted) {
            map_wall_material_set(grid_offset, wanted);
        }
    }

    const e_building_type paint_fallback = write_material ? BUILDING_NONE : wall_type;
    map_tiles_foreach_region_tile_ex(tile.shifted(-1, -1), tile.shifted(1, 1), [paint_fallback](tile2i t) {
        set_image(t, paint_fallback);
    });

    return tile_set;
}

int building_mud_wall::preview::construction_update(build_planner &p, tile2i start, tile2i end) const {
    return place_wall(true, start, end, BUILDING_MUD_WALL);
}

int building_mud_wall::preview::construction_place(build_planner &planer, tile2i start, tile2i end, int orientation, int variant) const {
    return place_wall(false, start, end, BUILDING_MUD_WALL);
}

int building_brick_wall::preview::construction_update(build_planner &p, tile2i start, tile2i end) const {
    return building_mud_wall::place_wall(true, start, end, BUILDING_BRICK_WALL);
}

int building_brick_wall::preview::construction_place(build_planner &planer, tile2i start, tile2i end, int orientation, int variant) const {
    return building_mud_wall::place_wall(false, start, end, BUILDING_BRICK_WALL);
}

int building_wall::preview::construction_update(build_planner &p, tile2i start, tile2i end) const {
    return building_mud_wall::place_wall(true, start, end, BUILDING_WALL);
}

int building_wall::preview::construction_place(build_planner &planer, tile2i start, tile2i end, int orientation, int variant) const {
    return building_mud_wall::place_wall(false, start, end, BUILDING_WALL);
}
