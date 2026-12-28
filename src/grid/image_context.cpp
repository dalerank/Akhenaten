#include "image_context.h"
#include "grid/orientation.h"

#include "city/city_buildings.h"
#include "core/core.h"
#include "core/log.h"
#include "grid/building.h"
#include "grid/elevation.h"
#include "grid/grid.h"
#include "grid/property.h"
#include "grid/terrain.h"
#include "grid/tiles.h"
#include "grid/canals.h"
#include "building/building_wall.h"
#include "das/das_vm.h"
#include "moisture.h"
#include "scenario/earthquake.h"

#include <algorithm>
#include <array>
#include <iterator>
#include <vector>

extern bool city_has_loaded;

struct terrain_image_context {
    unsigned char tiles[MAP_IMAGE_MAX_TILES]{};
    unsigned char offset_for_orientation[4]{};
    unsigned char canal_offset = 0;
    unsigned char max_item_offset = 0;
    unsigned char current_item_offset = 0;
};

// 0 = no match, 1 = match, 2 = don't care (in tiles[])
// All image_context rows live in src/scripts/das/look/image_context.das
//
// Neighbor order:
// [5][6][7]
// [4]   [0]
// [3][2][1]

using image_context_rows = std::vector<terrain_image_context>;

static std::array<image_context_rows, CONTEXT_MAX_ITEMS> g_contexts;
static das_table_reset reset_image_contexts([] { g_contexts = {}; });

static void clear_current_offset(image_context_rows& rows) {
    for (auto& row : rows) {
        row.current_item_offset = 0;
    }
}

void map_image_context_add(e_terrain_image_context group, const std::vector<int>& tiles,
  const std::vector<int>& offsets, int variants, int canal) {
    terrain_image_context item;
    if (group < 0 || group >= CONTEXT_MAX_ITEMS || tiles.size() != std::size(item.tiles)
        || offsets.size() != std::size(item.offset_for_orientation)) {
        logs::warn("[tiles] row of image context %d is ignored: %d neighbours and %d offsets instead of %d and %d",
          (int)group, (int)tiles.size(), (int)offsets.size(), (int)std::size(item.tiles),
          (int)std::size(item.offset_for_orientation));
        return;
    }
    std::copy(tiles.begin(), tiles.end(), item.tiles);
    std::copy(offsets.begin(), offsets.end(), item.offset_for_orientation);
    item.canal_offset = canal;
    item.max_item_offset = variants;
    g_contexts[group].push_back(item);
}

void ANK_REGISTER_CONFIG_ITERATOR(config_load_image_context) {
    for (const image_context_rows& rows : g_contexts) {
        verify_no_crash(!rows.empty() && "image_context table missing");
    }

    if (city_has_loaded) {
        map_tiles_update_all_roads();
        map_tiles_river_refresh_entire();
        map_tiles_update_all_earthquake();
        map_canal_update_all_tiles(0);
        building_mud_wall::update_all_walls();
    }
}

void map_image_context_init(void) {
    for (image_context_rows& rows : g_contexts) {
        clear_current_offset(rows);
    }
}

void map_image_context_reset_water(void) {
    clear_current_offset(g_contexts[CONTEXT_WATER]);
}

void map_image_context_reset_elevation(void) {
    clear_current_offset(g_contexts[CONTEXT_ELEVATION]);
}

bool map_image_context_context_matches_tiles(const terrain_image_context* context, const image_tiles_vec& tiles) {
    for (int i = 0; i < MAP_IMAGE_MAX_TILES; i++) {
        if (context->tiles[i] != 2 && tiles[i] != context->tiles[i]) // if pattern isn't "2", it must match!
            return false;
    }
    return true;
}

void map_image_context_fill_matches_grass(tile2i tile, int match_value, int no_match_value, image_tiles_vec& tiles) {
    const int grid_offset = tile.grid_offset();
    for (int i = 0; i < MAP_IMAGE_MAX_TILES; i++) {
        int moisture = map_moisture_get(grid_offset + map_grid_direction_delta(i));
        if (moisture & MOISTURE_TRANSITION)
            tiles[i] = no_match_value;
        else if (moisture >= 46 && moisture <= 50)
            tiles[i] = match_value;
        else
            tiles[i] = no_match_value;
    }
}

terrain_image map_image_context_get_terrain_image(e_terrain_image_context group, const image_tiles_vec& tiles) {
    terrain_image result;

    result.is_valid = 0;
    auto& rows = g_contexts[group];
    for (auto& context : rows) {
        if (map_image_context_context_matches_tiles(&context, tiles)) {
            context.current_item_offset++;
            if (context.current_item_offset >= context.max_item_offset)
                context.current_item_offset = 0;

            result.is_valid = 1;
            result.group_offset = context.offset_for_orientation[map_view_orientation() / 2];
            result.item_offset = context.current_item_offset;
            result.canal_offset = context.canal_offset;
            break;
        }
    }

    return result;
}

terrain_image map_image_context_get_elevation(int grid_offset, int elevation) {
    image_tiles_vec tiles;
    for (int i = 0; i < MAP_IMAGE_MAX_TILES; i++) {
        tiles[i] = map_elevation_at(grid_offset + map_grid_direction_delta(i)) >= elevation ? 1 : 0;
    }
    return map_image_context_get_terrain_image(CONTEXT_ELEVATION, tiles);
}

terrain_image map_image_context_get_earthquake(int grid_offset) {
    image_tiles_vec tiles;
    for (int i = 0; i < MAP_IMAGE_MAX_TILES; i++) {
        int offset = grid_offset + map_grid_direction_delta(i);
        tiles[i] = (map_terrain_is(offset, TERRAIN_ROCK) && map_property_is_plaza_or_earthquake(tile2i(grid_offset))) ? 1 : 0;
    }
    return map_image_context_get_terrain_image(CONTEXT_EARTHQUAKE, tiles);
}

terrain_image map_image_context_get_shore(tile2i tile) {
    image_tiles_vec tiles;
    map_image_context_fill_matches(tile, TERRAIN_WATER, { 0, 1 }, tiles);
    return map_image_context_get_terrain_image(CONTEXT_WATER, tiles);
}

terrain_image map_image_context_get_river(tile2i tile) {
    image_tiles_vec tiles;
    map_image_context_fill_matches(tile, TERRAIN_DEEPWATER, { 1, 0 }, tiles);
    return map_image_context_get_terrain_image(CONTEXT_DEEPWATER, tiles);
}

terrain_image map_image_context_get_floodplain_shore(tile2i tile) {
    image_tiles_vec tiles;
    map_image_context_fill_matches(tile, TERRAIN_FLOODPLAIN, { 0, 1 }, tiles);
    return map_image_context_get_terrain_image(CONTEXT_DEEPWATER, tiles);
}

terrain_image map_image_context_get_floodplain_waterline(tile2i tile) {
    image_tiles_vec tiles;
    map_image_context_fill_matches(tile, TERRAIN_WATER, { 1, 0 } , tiles);
    return map_image_context_get_terrain_image(CONTEXT_FLOODSYSTEM, tiles);
}

terrain_image map_image_context_get_reeds_transition(tile2i tile) {
    image_tiles_vec tiles;
    map_image_context_fill_matches(tile, TERRAIN_MARSHLAND, { 1, 0 }, tiles);
    return map_image_context_get_terrain_image(CONTEXT_FLOODSYSTEM, tiles);
}

terrain_image map_image_context_get_grass_corners(tile2i tile) {
    image_tiles_vec tiles;
    map_image_context_fill_matches_grass(tile, 1, 0, tiles);
    return map_image_context_get_terrain_image(CONTEXT_GRASSCORNERS, tiles);
}

terrain_image map_image_context_get_wall_gatehouse(tile2i tile) {
    image_tiles_vec tiles = {0, 0, 0, 0, 0, 0, 0, 0};
    bool near_gatehouse = false;
    for (int i = 0; i < MAP_IMAGE_MAX_TILES; ++i) {
        const int grid_offset = tile.grid_offset() + map_grid_direction_delta(i);
        const bool gatehouse = (i % 2) == 0 && map_terrain_is(grid_offset, TERRAIN_GATEHOUSE);
        near_gatehouse |= gatehouse;
        tiles[i] = (gatehouse || map_terrain_is(grid_offset, TERRAIN_WALL)) ? 1 : 0;
    }
    if (!near_gatehouse) {
        return {};
    }
    return map_image_context_get_terrain_image(CONTEXT_WALL_GATEHOUSE, tiles);
}

void map_image_context_set_tiles_road(tile2i tile, image_tiles_vec& tiles) {
    map_image_context_fill_matches(tile, TERRAIN_ROAD, { 1, 0 }, tiles);
    const int grid_offset = tile.grid_offset();
    for (int i = 0; i < MAP_IMAGE_MAX_TILES; i += 2) {
        int offset = grid_offset + map_grid_direction_delta(i);
        if (map_terrain_is(offset, TERRAIN_GATEHOUSE)) {
            building* b = city_buildings().at(offset);
            if (b->type == BUILDING_MUD_GATEHOUSE && b->orientation == 1 + ((i / 2) & 1)) { // 1,2,1,2
                tiles[i] = 1;
            }
        } else if (map_terrain_is(offset, TERRAIN_ACCESS_RAMP)) {
            tiles[i] = 1;
        } else if (map_terrain_is(offset, TERRAIN_BUILDING)) {
            building* b = city_buildings().at(offset);
            //if (b->type == BUILDING_GRANARY) {
            //    tiles[i] = (offset == b->tile.grid_offset() + GRID_OFFSET(1, 0)) ? 1 : 0;
            //    tiles[i] |= (offset == b->tile.grid_offset() + GRID_OFFSET(0, 1)) ? 1 : 0;
            //    tiles[i] |= (offset == b->tile.grid_offset() + GRID_OFFSET(2, 1)) ? 1 : 0;
            //    tiles[i] |= (offset == b->tile.grid_offset() + GRID_OFFSET(1, 2)) ? 1 : 0;
            //}
        }
    }
}

terrain_image map_image_context_get_dirt_road(tile2i tile) {
    image_tiles_vec tiles;
    map_image_context_set_tiles_road(tile, tiles);
    return map_image_context_get_terrain_image(CONTEXT_DIRT_ROAD, tiles);
}

terrain_image map_image_context_get_paved_road(tile2i tile) {
    image_tiles_vec tiles;
    map_image_context_set_tiles_road(tile, tiles);
    return map_image_context_get_terrain_image(CONTEXT_PAVED_ROAD, tiles);
}

void map_image_context_fill_matches(tile2i tile, int terrain, match_option match, image_tiles_vec &tiles) {
    const int grid_offset = tile.grid_offset();

    for (int i = 0; i < MAP_IMAGE_MAX_TILES; i++) {
        const int t_offset = grid_offset + map_grid_direction_delta(i);
        tiles[i] = map_terrain_is(t_offset, terrain) ? match.match : match.nomatch;
    }
}

void map_image_context_fill_matches(tile2i tile, int terrain, e_building_type btype, match_option match, image_tiles_vec &tiles) {
    const int grid_offset = tile.grid_offset();

    for (int i = 0; i < MAP_IMAGE_MAX_TILES; i++) {
        const int tile_ter = map_terrain_get(grid_offset + map_grid_direction_delta(i));

        const bool is_building = !!(tile_ter & TERRAIN_BUILDING);
        if (is_building) {
            const int tile_bid = map_building_at(tile);
            const int tile_btype = building_get(tile_bid)->type;
            tiles[i] = (tile_bid == btype) ? match.match : match.nomatch;
        } else {
            tiles[i] = !!(tile_ter & terrain) ? match.match : match.nomatch;
        }
    }
}

