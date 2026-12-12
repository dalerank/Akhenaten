#include "orientation.h"

#include "building.h"
#include "building/monuments.h"
#include "building/construction/build_planner.h"
#include "building/monument_mastaba.h"
#include "building/building_statue.h"
#include "building/building_wall.h"
#include "core/direction.h"
#include "core/log.h"
#include "core/xvalue.h"
#include "figuretype/wall.h"
#include "game/undo.h"
#include "graphics/image.h"
#include "graphics/image_groups.h"
#include "grid/bridge.h"
#include "scenario/earthquake.h"
#include "grid/building_tiles.h"
#include "grid/grid.h"
#include "grid/trees.h"
#include "grid/property.h"
#include "grid/gardens.h"
#include "grid/routing/routing.h"
#include "grid/terrain.h"
#include "grid/tiles.h"
#include "grid/water.h"
#include "grid/canals.h"
#include "image.h"
#include "js/js_register.h"

using e_venue_mode_tokens_t = token_holder<e_venue_mode_orientation, e_venue_mode_booth, e_venue_mode_festival_square>;
const e_venue_mode_tokens_t ANK_CONFIG_ENUM(e_venue_mode_tokens);

static void determine_leftmost_tile() {
    int orientation = map_view_orientation();
    int grid_offset = scenario_map_data()->start_offset;
    for (int y = 0; y < scenario_map_data()->height; y++, grid_offset += scenario_map_data()->border_size) {
        for (int x = 0; x < scenario_map_data()->width; x++, grid_offset++) {
            int size = map_property_multi_tile_size(grid_offset);
            if (size == 1) {
                map_property_mark_draw_tile(grid_offset);
                continue;
            }
            map_property_clear_draw_tile(grid_offset);
            int dx = orientation == DIR_4_BOTTOM_LEFT || orientation == DIR_6_TOP_LEFT ? size - 1 : 0;
            int dy = orientation == DIR_0_TOP_RIGHT || orientation == DIR_6_TOP_LEFT ? size - 1 : 0;
            if (map_property_is_multi_tile_xy(grid_offset, dx, dy))
                map_property_mark_draw_tile(grid_offset);
        }
    }
}

struct view_orientation_t {
    int value = 0;
};

int map_view_orientation() {
    return xvalue<view_orientation_t>::ref().value;
}

void map_view_orientation_set(int orientation) {
    xvalue<view_orientation_t>::ref().value = orientation;
}

int map_view_relative_orientation(int orientation_absolute) {
    return (4 + orientation_absolute - map_view_orientation() / 2) % 4;
}

int map_view_absolute_orientation(int orientation_relative) {
    return (4 + orientation_relative + map_view_orientation() / 2) % 4;
}

void map_orientation_change(int counter_clockwise) {
    map_tiles_remove_entry_exit_flags();
    game_undo_disable();
    determine_leftmost_tile();

    map_tiles_update_all_elevation();
    map_tiles_river_refresh_entire();
    map_tiles_update_all_earthquake();
    map_tiles_update_all_rocks();
    map_tiles_gardens_update_all();

    map_tiles_add_entry_exit_flags();

    map_tiles_update_all_empty_land();
    map_tiles_update_all_meadow();
    map_tiles_upadte_all_marshland_tiles();
    map_tree_update_all_tiles();
    map_tiles_update_all_rubble();
    map_tiles_update_all_roads();
    map_tiles_update_all_plazas();
    building_mud_wall::update_all_walls();
    map_canal_update_all_tiles(0);

    map_orientation_update_buildings();
    map_bridge_update_after_rotate(counter_clockwise);
    routing().update_walls();

    figure_tower_sentry_reroute();
    //figure_hippodrome_horse_reroute();
    city_planner().update_orientations(false);
}

void map_orientation_update_buildings() {
    int map_orientation = map_view_orientation();
    int orientation_is_top_bottom = map_orientation == DIR_0_TOP_RIGHT || map_orientation == DIR_4_BOTTOM_LEFT;
    for (int i = 1; i < MAX_BUILDINGS; i++) {
        building* b = building_get(i);
        if (b->state == BUILDING_STATE_UNUSED) {
            continue;
        }

        int image_id;
        switch (b->type) {
        default:
            if (b->is_main()) {
                b->dcast()->update_map_orientation(map_orientation);
            }
            break;

        case BUILDING_RESERVED_TRIUMPHAL_ARCH_56:
            if (b->orientation == 1) {
                if (orientation_is_top_bottom)
                    image_id = image_id_from_group(GROUP_BUILDING_TRIUMPHAL_ARCH);
                else {
                    image_id = image_id_from_group(GROUP_BUILDING_TRIUMPHAL_ARCH, 2);
                }
            } else {
                if (orientation_is_top_bottom)
                    image_id = image_id_from_group(GROUP_BUILDING_TRIUMPHAL_ARCH, 2);
                else {
                    image_id = image_id_from_group(GROUP_BUILDING_TRIUMPHAL_ARCH);
                }
            }
            map_building_tiles_add(i, b->tile, b->size, image_id, TERRAIN_BUILDING);
            map_terrain_add_triumphal_arch_roads(b->tile.x(), b->tile.y(), b->orientation);
            break;
        }
    }
}

const uint8_t BOOTH_ROAD_POSITIONS[4][2][2] = {
  {
    {0, 1},
    {1, 1},
  },
  {
    {1, 0},
    {1, 1},
  },
  {
    {1, 1},
    {1, 0},
  },
  {
    {1, 1},
    {0, 1},
  },
};

const uint8_t BANDSTAND_ROAD_POSITIONS[4][3][3] = {
  {
    {0, 1, 0},
    {0, 1, 0},
    {1, 1, 1},
  },
  {
    {1, 0, 0},
    {1, 1, 1},
    {1, 0, 0},
  },
  {
    {1, 1, 1},
    {0, 1, 0},
    {0, 1, 0},
  },
  {
    {0, 0, 1},
    {1, 1, 1},
    {0, 0, 1},
  },
};

const uint8_t PAVILLION_ROAD_POSITIONS[4][4][4] = {
  {
    {0, 0, 1, 0},
    {0, 0, 1, 0},
    {0, 0, 1, 0},
    {1, 1, 1, 1},
  },
  {
    {1, 0, 0, 0},
    {1, 0, 0, 0},
    {1, 1, 1, 1},
    {1, 0, 0, 0},
  },
  {
    {1, 1, 1, 1},
    {0, 1, 0, 0},
    {0, 1, 0, 0},
    {0, 1, 0, 0},
  },
  {
    {0, 0, 0, 1},
    {1, 1, 1, 1},
    {0, 0, 0, 1},
    {0, 0, 0, 1},
  },
};

const uint8_t FESTIVAL_ROAD_POSITIONS[5][5] = {
  {0, 0, 1, 0, 0},
  {0, 0, 1, 0, 0},
  {1, 1, 1, 1, 1},
  {0, 0, 1, 0, 0},
  {0, 0, 1, 0, 0},
};

bool map_orientation_for_venue(int x, int y, e_venue_mode_orientation mode, int* building_orientation) {
    *building_orientation = 0;
    int num_correct_road_tiles[8] = {0, 0, 0, 0, 0, 0, 0, 0};

    int grid_offset = MAP_OFFSET(x, y);
    for (int y_delta = 0; y_delta < mode + 2; y_delta++) {
        for (int x_delta = 0; x_delta < mode + 2; x_delta++) {
            int offset_check = grid_offset + GRID_OFFSET(x_delta, y_delta);
            const bool is_road = map_terrain_is(offset_check, TERRAIN_ROAD);
            const bool is_building = map_terrain_is(offset_check, TERRAIN_BUILDING);
            const bool is_not_clear = map_terrain_is(offset_check, TERRAIN_NOT_CLEAR);
            if (is_building || (is_not_clear && !is_road)) {
                return false;
            } else {
                for (int orientation_check = 0; orientation_check < 8; orientation_check++) {
                    int tile_road_checked_against = 0;
                    int half_orientation_check = orientation_check / 2;
                    switch (mode) {
                    case e_venue_mode_booth: // only 4 orientations
                        tile_road_checked_against = BOOTH_ROAD_POSITIONS[half_orientation_check][y_delta][x_delta];
                        break;
                    case e_venue_mode_bandstand: // only 4 orientations
                        tile_road_checked_against = BANDSTAND_ROAD_POSITIONS[half_orientation_check][y_delta][x_delta];
                        break;
                    case e_venue_mode_pavilion: // ugh...
                        switch (orientation_check) {
                        case 0:
                            tile_road_checked_against = PAVILLION_ROAD_POSITIONS[0][y_delta][x_delta];
                            break;
                        case 1:
                            tile_road_checked_against = PAVILLION_ROAD_POSITIONS[0][y_delta][3 - x_delta];
                            break;
                        case 2:
                            tile_road_checked_against = PAVILLION_ROAD_POSITIONS[1][y_delta][x_delta];
                            break;
                        case 3:
                            tile_road_checked_against = PAVILLION_ROAD_POSITIONS[1][3 - y_delta][x_delta];
                            break;
                        case 4:
                            tile_road_checked_against = PAVILLION_ROAD_POSITIONS[2][y_delta][x_delta];
                            break;
                        case 5:
                            tile_road_checked_against = PAVILLION_ROAD_POSITIONS[2][y_delta][3 - x_delta];
                            break;
                        case 6:
                            tile_road_checked_against = PAVILLION_ROAD_POSITIONS[3][y_delta][x_delta];
                            break;
                        case 7:
                            tile_road_checked_against = PAVILLION_ROAD_POSITIONS[3][3 - y_delta][x_delta];
                            break;
                        }
                        break;
                    case e_venue_mode_festival_square: // only one orientation
                        orientation_check = 7;
                        tile_road_checked_against = FESTIVAL_ROAD_POSITIONS[y_delta][x_delta];
                        break;
                    }

                    const int road_v = is_road ? 1 : 0;
                    if (tile_road_checked_against == road_v) {
                        num_correct_road_tiles[orientation_check]++;
                    }
                }
            }
        }
    }

    // check the final count and return orientation
    for (int orientation_check = 0; orientation_check < 8; orientation_check++) {
        if (num_correct_road_tiles[orientation_check] == (mode + 2) * (mode + 2)) { // check if the num of correct tiles is ALL of them (n x n)
            if (mode == e_venue_mode_booth) {
                // Booth has 4 orientations stored as even indices; odds share the
                // same road mask. Skipping odds avoids the fallthrough that used
                // offset {0,0} (= map tile 0) for the exterior-road check.
                if (orientation_check & 1) {
                    continue;
                }
                std::pair<int, int> offset = {0, 0};
                switch (orientation_check) {
                case 0: offset = {grid_offset + GRID_OFFSET(1, 2), grid_offset + GRID_OFFSET(2, 1)}; break;
                case 2: offset = {grid_offset + GRID_OFFSET(-1, 1), grid_offset + GRID_OFFSET(0, 2)}; break;
                case 4: offset = {grid_offset + GRID_OFFSET(0, -1), grid_offset + GRID_OFFSET(-1, 0)}; break;
                case 6: offset = {grid_offset + GRID_OFFSET(1, -1), grid_offset + GRID_OFFSET(2, 0)}; break;
                }

                if (map_terrain_is(offset.first, TERRAIN_ROAD) || map_terrain_is(offset.second, TERRAIN_ROAD)) {
                    *building_orientation = orientation_check;
                    return true;
                }
            } else {
                *building_orientation = orientation_check;
                return true;
            }
        }
    }
    return false;
}

bool map_orientation_for_venue_with_map_orientation(tile2i tile, e_venue_mode_orientation mode, int* building_orientation) {
    int x = tile.x();
    int y = tile.y();
    int map_orientation = map_view_orientation();
    switch (map_orientation) {
    case 2: // east
        x -= (mode + 1);
        break;
    case 4: // south
        x -= (mode + 1);
        y -= (mode + 1);
        break;
    case 6: // west
        y -= (mode + 1);
        break;
    }
    return map_orientation_for_venue(x, y, mode, building_orientation);
}

int map_venue_orient_to_view(int map_orientation) {
    return (map_orientation + (8 - map_view_orientation())) % 8;
}

bool map_venue_ghost_orientation(tile2i tile, e_venue_mode_orientation mode, int* view_orientation) {
    int map_orientation = 0;
    if (!map_orientation_for_venue_with_map_orientation(tile, mode, &map_orientation)) {
        return false;
    }
    *view_orientation = map_venue_orient_to_view(map_orientation);
    return true;
}

int map_orientation_for_gatehouse(int x, int y) {
    switch (map_view_orientation()) {
    case DIR_2_BOTTOM_RIGHT:
        x--;
        break;
    case DIR_4_BOTTOM_LEFT:
        x--;
        y--;
        break;
    case DIR_6_TOP_LEFT:
        y--;
        break;
    }
    int grid_offset = MAP_OFFSET(x, y);
    int num_road_tiles_within = 0;
    int road_tiles_within_flags = 0;
    // tiles within gate, flags:
    // 1  2
    // 4  8
    if (map_terrain_is(MAP_OFFSET(x, y), TERRAIN_ROAD)) {
        road_tiles_within_flags |= 1;
        num_road_tiles_within++;
    }
    if (map_terrain_is(grid_offset + GRID_OFFSET(1, 0), TERRAIN_ROAD)) {
        road_tiles_within_flags |= 2;
        num_road_tiles_within++;
    }
    if (map_terrain_is(grid_offset + GRID_OFFSET(0, 1), TERRAIN_ROAD)) {
        road_tiles_within_flags |= 4;
        num_road_tiles_within++;
    }
    if (map_terrain_is(grid_offset + GRID_OFFSET(1, 1), TERRAIN_ROAD)) {
        road_tiles_within_flags |= 8;
        num_road_tiles_within++;
    }

    if (num_road_tiles_within != 2 && num_road_tiles_within != 4)
        return 0;

    if (num_road_tiles_within == 2) {
        if (road_tiles_within_flags == 6 || road_tiles_within_flags == 9) { // diagonals
            return 0;
        }
        if (road_tiles_within_flags == 5 || road_tiles_within_flags == 10) { // top to bottom
            return 1;
        }
        if (road_tiles_within_flags == 3 || road_tiles_within_flags == 12) { // left to right
            return 2;
        }
        return 0;
    }
    // all 4 tiles are road: check adjacent roads
    int num_road_tiles_top = 0;
    int num_road_tiles_right = 0;
    int num_road_tiles_bottom = 0;
    int num_road_tiles_left = 0;
    // top
    if (map_terrain_is(grid_offset + GRID_OFFSET(0, -1), TERRAIN_ROAD))
        num_road_tiles_top++;

    if (map_terrain_is(grid_offset + GRID_OFFSET(1, -1), TERRAIN_ROAD))
        num_road_tiles_top++;

    // bottom
    if (map_terrain_is(grid_offset + GRID_OFFSET(0, 2), TERRAIN_ROAD))
        num_road_tiles_bottom++;

    if (map_terrain_is(grid_offset + GRID_OFFSET(1, 2), TERRAIN_ROAD))
        num_road_tiles_bottom++;

    // left
    if (map_terrain_is(grid_offset + GRID_OFFSET(-1, 0), TERRAIN_ROAD))
        num_road_tiles_left++;

    if (map_terrain_is(grid_offset + GRID_OFFSET(-1, 1), TERRAIN_ROAD))
        num_road_tiles_left++;

    // right
    if (map_terrain_is(grid_offset + GRID_OFFSET(2, 0), TERRAIN_ROAD))
        num_road_tiles_right++;

    if (map_terrain_is(grid_offset + GRID_OFFSET(2, 1), TERRAIN_ROAD))
        num_road_tiles_right++;

    // determine direction
    if (num_road_tiles_top || num_road_tiles_bottom) {
        if (num_road_tiles_left || num_road_tiles_right)
            return 0;

        return 1;
    } else if (num_road_tiles_left || num_road_tiles_right)
        return 2;

    return 0;
}
int map_orientation_for_triumphal_arch(int x, int y) {
    switch (map_view_orientation()) {
    case DIR_2_BOTTOM_RIGHT:
        x -= 2;
        break;
    case DIR_4_BOTTOM_LEFT:
        x -= 2;
        y -= 2;
        break;
    case DIR_6_TOP_LEFT:
        y -= 2;
        break;
    }
    int num_road_tiles_top_bottom = 0;
    int num_road_tiles_left_right = 0;
    int num_blocked_tiles = 0;

    int grid_offset = MAP_OFFSET(x, y);
    // check corner tiles
    if (map_terrain_is(grid_offset, TERRAIN_NOT_CLEAR))
        num_blocked_tiles++;

    if (map_terrain_is(grid_offset + GRID_OFFSET(2, 0), TERRAIN_NOT_CLEAR))
        num_blocked_tiles++;

    if (map_terrain_is(grid_offset + GRID_OFFSET(0, 2), TERRAIN_NOT_CLEAR))
        num_blocked_tiles++;

    if (map_terrain_is(grid_offset + GRID_OFFSET(2, 2), TERRAIN_NOT_CLEAR))
        num_blocked_tiles++;

    // road tiles top to bottom
    int top_offset = grid_offset + GRID_OFFSET(1, 0);
    if ((map_terrain_get(top_offset) & TERRAIN_NOT_CLEAR) == TERRAIN_ROAD)
        num_road_tiles_top_bottom++;
    else if (map_terrain_is(top_offset, TERRAIN_NOT_CLEAR))
        num_blocked_tiles++;

    int bottom_offset = grid_offset + GRID_OFFSET(1, 2);
    if ((map_terrain_get(bottom_offset) & TERRAIN_NOT_CLEAR) == TERRAIN_ROAD)
        num_road_tiles_top_bottom++;
    else if (map_terrain_is(bottom_offset, TERRAIN_NOT_CLEAR))
        num_blocked_tiles++;

    // road tiles left to right
    int left_offset = grid_offset + GRID_OFFSET(0, 1);
    if ((map_terrain_get(left_offset) & TERRAIN_NOT_CLEAR) == TERRAIN_ROAD)
        num_road_tiles_left_right++;
    else if (map_terrain_is(left_offset, TERRAIN_NOT_CLEAR))
        num_blocked_tiles++;

    int right_offset = grid_offset + GRID_OFFSET(2, 1);
    if ((map_terrain_get(right_offset) & TERRAIN_NOT_CLEAR) == TERRAIN_ROAD)
        num_road_tiles_left_right++;
    else if (map_terrain_is(right_offset, TERRAIN_NOT_CLEAR))
        num_blocked_tiles++;

    // center tile
    int center_offset = grid_offset + GRID_OFFSET(2, 1);
    if ((map_terrain_get(center_offset) & TERRAIN_NOT_CLEAR) == TERRAIN_ROAD) {
        // do nothing
    } else if (map_terrain_is(center_offset, TERRAIN_NOT_CLEAR))
        num_blocked_tiles++;

    // judgement time
    if (num_blocked_tiles)
        return 0;

    if (!num_road_tiles_left_right && !num_road_tiles_top_bottom)
        return 0; // no road: can't determine direction

    if (num_road_tiles_top_bottom == 2 && !num_road_tiles_left_right)
        return 1;

    if (num_road_tiles_left_right == 2 && !num_road_tiles_top_bottom)
        return 2;

    return 0;
}
