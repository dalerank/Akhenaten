#include "tiles.h"
#include "grid/orientation.h"

#include "city/map.h"
#include "core/direction.h"
#include "core/image_ids.h"
#include "core/image_groups.h"
#include "grid/canals.h"
#include "grid/building.h"
#include "grid/building_tiles.h"
#include "grid/elevation.h"
#include "grid/figure.h"
#include "grid/trees.h"
#include "grid/image.h"
#include "grid/image_context.h"
#include "grid/property.h"
#include "grid/random.h"
#include "grid/terrain.h"

#include "building/building_road.h"
#include "building/building_dike.h"
#include "city/city.h"
#include "city/city_floods.h"
#include "core/calc.h"
#include "water.h"

// #define OFFSET(x,y) (x + GRID_SIZE_PH * y)

#define FORBIDDEN_TERRAIN_MEADOW (TERRAIN_CANAL | TERRAIN_ELEVATION | TERRAIN_ACCESS_RAMP | TERRAIN_RUBBLE | TERRAIN_ROAD | TERRAIN_BUILDING | TERRAIN_GARDEN)
#define FORBIDDEN_TERRAIN_RUBBLE (TERRAIN_CANAL | TERRAIN_ELEVATION | TERRAIN_ACCESS_RAMP | TERRAIN_ROAD | TERRAIN_BUILDING | TERRAIN_GARDEN)

// #include <chrono>
#include "floodplain.h"
#include "moisture.h"
#include "vegetation.h"

static int is_clear(int grid_offset, int size, int allowed_terrain, bool check_image, int check_figures = 2) {
    int x = MAP_X(grid_offset);
    int y = MAP_Y(grid_offset);

    if (!map_grid_is_inside(tile2i(x, y), size)) {
        return 0;
    }

    for (int dy = 0; dy < size; dy++) {
        for (int dx = 0; dx < size; dx++) {
            int grid_offset = MAP_OFFSET(x + dx, y + dy);
            if (map_terrain_is(grid_offset, TERRAIN_NOT_CLEAR & allowed_terrain)) {
                return 0;
            } else if (check_figures && map_has_figure_at(grid_offset)) {
                // check for figures in the way?
                if (check_figures == CLEAR_LAND_CHECK_FIGURES_ANYWHERE) {
                    return 0;
                } else if (check_figures == CLEAR_LAND_CHECK_FIGURES_OUTSIDE_ROAD && !map_terrain_is(grid_offset, TERRAIN_ROAD)) {
                    return 0;
                }
            } else if (check_image && map_image_at(grid_offset)) {
                return 0;
            }

            if (allowed_terrain & TERRAIN_FLOODPLAIN) {
                if (map_terrain_exists_tile_in_radius_with_type(tile2i(x + dx, y + dy), 1, 1, TERRAIN_FLOODPLAIN)) {
                    return 0;
                }
            }
        }
    }
    return 1;
}

int map_tiles_are_clear(int grid_offset, int size, int disallowed_terrain, int check_figures) {
    return is_clear(grid_offset, size, disallowed_terrain, false, check_figures);
}

static bool terrain_no_image_at(int grid_offset, int radius) {
    //    if (map_image_at(grid_offset) != 0) return false;
    if (radius >= 2) {
        if (map_image_at(grid_offset + GRID_OFFSET(1, 0)) != 0)
            return false;
        if (map_image_at(grid_offset + GRID_OFFSET(1, 1)) != 0)
            return false;
        if (map_image_at(grid_offset + GRID_OFFSET(0, 1)) != 0)
            return false;
    }
    if (radius >= 3) {
        if (map_image_at(grid_offset + GRID_OFFSET(2, 0)) != 0)
            return false;
        if (map_image_at(grid_offset + GRID_OFFSET(2, 1)) != 0)
            return false;
        if (map_image_at(grid_offset + GRID_OFFSET(2, 2)) != 0)
            return false;
        if (map_image_at(grid_offset + GRID_OFFSET(1, 2)) != 0)
            return false;
        if (map_image_at(grid_offset + GRID_OFFSET(0, 2)) != 0)
            return false;
    }
    return true;
}
static bool is_updatable_rock(int grid_offset) {
    return map_terrain_is(grid_offset, TERRAIN_ROCK) && !map_property_is_plaza_or_earthquake(tile2i(grid_offset))
           && !map_terrain_is(grid_offset, TERRAIN_ELEVATION | TERRAIN_ACCESS_RAMP);
}
static void clear_rock_image(int grid_offset) {
    if (is_updatable_rock(grid_offset)) {
        map_image_set(grid_offset, 0);
        map_property_set_multi_tile_size(grid_offset, 1);
        map_property_mark_draw_tile(grid_offset);
    }
}
static bool area_is_plain_rock(tile2i tile, int size) {
    if (!map_terrain_all_tiles_in_area_are(tile, size, TERRAIN_ROCK)) {
        return false;
    }
    for (int dy = 0; dy < size; dy++) {
        for (int dx = 0; dx < size; dx++) {
            if (map_terrain_is(tile.shifted(dx, dy).grid_offset(),
                  TERRAIN_ORE | TERRAIN_UNK_02 | TERRAIN_ROCK_NEAR_MONUMENT)) {
                return false;
            }
        }
    }
    return true;
}

constexpr uint32_t TERRAIN_CLIFF = TERRAIN_ROCK | TERRAIN_ROCK_NEAR_MONUMENT;

static bool is_cliff(int grid_offset) {
    return ((uint32_t)map_terrain_get(grid_offset) & TERRAIN_CLIFF) == TERRAIN_CLIFF;
}

static int cliff_image_turned(int first_image, int variants, int turns, int turn) {
    const int view_turn = map_view_orientation() / 2;
    return first_image + variants * ((turn + view_turn) % turns);
}

static int cliff_image_offset(int grid_offset) {
    enum { TOP, TOP_RIGHT, RIGHT, BOTTOM_RIGHT, BOTTOM, BOTTOM_LEFT, LEFT, TOP_LEFT, NEIGHBOURS };
    static const int dx[NEIGHBOURS] = {0, 1, 1, 1, 0, -1, -1, -1};
    static const int dy[NEIGHBOURS] = {-1, -1, 0, 1, 1, 1, 0, -1};
    enum { OUTER_CORNER = 0, INNER_CORNER = 12, SIDE = 24, FULL = 48, TWO_CORNERS = 72 };
    enum { CORNER_VARIANTS = 3, SIDE_VARIANTS = 6, FULL_VARIANTS = 24, TURNS = 4 };

    bool t[NEIGHBOURS];
    int count = 0;
    for (int i = 0; i < NEIGHBOURS; i++) {
        const int offset = grid_offset + GRID_OFFSET(dx[i], dy[i]);
        t[i] = (is_cliff(offset) && !map_terrain_is(offset, TERRAIN_DIKE)) || map_building_continues_cliff(offset);
        count += t[i] ? 1 : 0;
    }

    const unsigned random = (unsigned)map_random_get(grid_offset);
    const int corner_variant = random % CORNER_VARIANTS;
    const int side_variant = random % SIDE_VARIANTS;
    if (count == 8) {
        return FULL + random % FULL_VARIANTS;
    }
    if (count == 7) {
        if (!t[TOP_RIGHT]) {
            return cliff_image_turned(INNER_CORNER, CORNER_VARIANTS, TURNS, 0) + corner_variant;
        }
        if (!t[TOP_LEFT]) {
            return cliff_image_turned(INNER_CORNER, CORNER_VARIANTS, TURNS, 1) + corner_variant;
        }
        if (!t[BOTTOM_LEFT]) {
            return cliff_image_turned(INNER_CORNER, CORNER_VARIANTS, TURNS, 2) + corner_variant;
        }
        if (!t[BOTTOM_RIGHT]) {
            return cliff_image_turned(INNER_CORNER, CORNER_VARIANTS, TURNS, 3) + corner_variant;
        }
    } else if (count == 6) {
        if (!t[TOP_LEFT] && !t[BOTTOM_RIGHT]) {
            return cliff_image_turned(TWO_CORNERS, CORNER_VARIANTS, 2, 0) + corner_variant;
        }
        if (!t[TOP_RIGHT] && !t[BOTTOM_LEFT]) {
            return cliff_image_turned(TWO_CORNERS, CORNER_VARIANTS, 2, 1) + corner_variant;
        }
    }
    if (t[LEFT] && t[TOP_LEFT] && t[TOP] && t[TOP_RIGHT] && t[RIGHT]) {
        return cliff_image_turned(SIDE, SIDE_VARIANTS, TURNS, 0) + side_variant;
    }
    if (t[BOTTOM] && t[BOTTOM_LEFT] && t[LEFT] && t[TOP_LEFT] && t[TOP]) {
        return cliff_image_turned(SIDE, SIDE_VARIANTS, TURNS, 1) + side_variant;
    }
    if (t[RIGHT] && t[BOTTOM_RIGHT] && t[BOTTOM] && t[BOTTOM_LEFT] && t[LEFT]) {
        return cliff_image_turned(SIDE, SIDE_VARIANTS, TURNS, 2) + side_variant;
    }
    if (t[TOP] && t[TOP_RIGHT]) {
        if (t[RIGHT] && t[BOTTOM_RIGHT] && t[BOTTOM]) {
            return cliff_image_turned(SIDE, SIDE_VARIANTS, TURNS, 3) + side_variant;
        }
        if (t[RIGHT]) {
            return cliff_image_turned(OUTER_CORNER, CORNER_VARIANTS, TURNS, 0) + corner_variant;
        }
    }
    if (t[LEFT] && t[TOP_LEFT] && t[TOP]) {
        return cliff_image_turned(OUTER_CORNER, CORNER_VARIANTS, TURNS, 1) + corner_variant;
    }
    if (t[BOTTOM] && t[BOTTOM_LEFT] && t[LEFT]) {
        return cliff_image_turned(OUTER_CORNER, CORNER_VARIANTS, TURNS, 2) + corner_variant;
    }
    if (t[RIGHT] && t[BOTTOM_RIGHT] && t[BOTTOM]) {
        return cliff_image_turned(OUTER_CORNER, CORNER_VARIANTS, TURNS, 3) + corner_variant;
    }
    return -1;
}

static void set_cliff_image(int grid_offset) {
    if (!is_updatable_rock(grid_offset) || map_image_at(grid_offset) || !is_cliff(grid_offset)) {
        return;
    }
    const int offset = cliff_image_offset(grid_offset);
    if (offset >= 0) {
        map_image_set(grid_offset, image_id_from_group(GROUP_TERRAIN_CLIFF, offset));
    }
}

static void set_rock_image(int grid_offset) {
    tile2i tile(grid_offset);
    if (is_updatable_rock(grid_offset)) {
        if (!map_image_at(grid_offset)) {
            if (area_is_plain_rock(tile, 3) && terrain_no_image_at(grid_offset, 3)) { // 3-tile large rock
                int image_id = 12 + (map_random_get(grid_offset) & 1);
                if (map_terrain_exists_tile_in_radius_with_type(tile, 3, 4, TERRAIN_ELEVATION))
                    image_id = image_id_from_group(GROUP_TERRAIN_ELEVATION_ROCK, image_id);
                else
                    image_id = image_id_from_group(GROUP_TERRAIN_ROCK, image_id);

                map_building_tiles_add(0, tile, 3, image_id, TERRAIN_ROCK);
            } else if (area_is_plain_rock(tile, 2) && terrain_no_image_at(grid_offset, 2)) { // 2-tile large rock
                int image_id = 8 + (map_random_get(grid_offset) & 3);
                if (map_terrain_exists_tile_in_radius_with_type(tile, 2, 4, TERRAIN_ELEVATION))
                    image_id = image_id_from_group(GROUP_TERRAIN_ELEVATION_ROCK, image_id);
                else
                    image_id = image_id_from_group(GROUP_TERRAIN_ROCK, image_id);

                map_building_tiles_add(0, tile, 2, image_id, TERRAIN_ROCK);
            } else { // 1-tile large rock
                int image_id = map_random_get(grid_offset) & 7;
                if (map_terrain_exists_tile_in_radius_with_type(tile, 1, 4, TERRAIN_ELEVATION))
                    image_id = image_id_from_group(GROUP_TERRAIN_ELEVATION_ROCK, image_id);
                else
                    image_id = image_id_from_group(GROUP_TERRAIN_ROCK, image_id);

                map_image_set(grid_offset, image_id);
            }
        }
    }
}
static void set_ore_rock_image(int grid_offset) {
    tile2i tile(grid_offset);
    if (is_updatable_rock(grid_offset)) {
        if (!map_image_at(grid_offset)) {
            if (map_terrain_all_tiles_in_area_are(tile, 3, TERRAIN_ORE)
                && terrain_no_image_at(grid_offset, 3)) { // 3-tile large rock
                int image_id = 12 + (map_random_get(grid_offset) & 1);
                //                if (map_terrain_exists_tile_in_radius_with_type(x, y, 3, 4, TERRAIN_ELEVATION))
                //                    image_id += image_id_from_group(GROUP_TERRAIN_ELEVATION_ROCK);
                //                else
                image_id = image_id_from_group(GROUP_TERRAIN_ORE_ROCK, image_id);
                map_building_tiles_add(0, tile, 3, image_id, TERRAIN_ORE);
            } else if (map_terrain_all_tiles_in_area_are(tile, 2, TERRAIN_ORE) && terrain_no_image_at(grid_offset, 2)) { // 2-tile large rock
                int image_id = 8 + (map_random_get(grid_offset) & 3);
                //                if (map_terrain_exists_tile_in_radius_with_type(x, y, 2, 4, TERRAIN_ELEVATION))
                //                    image_id += image_id_from_group(GROUP_TERRAIN_ELEVATION_ROCK);
                //                else
                image_id = image_id_from_group(GROUP_TERRAIN_ORE_ROCK, image_id);
                map_building_tiles_add(0, tile, 2, image_id, TERRAIN_ORE);
            } else if (map_terrain_is(grid_offset, TERRAIN_ORE)) { // 1-tile large rock
                int image_id = map_random_get(grid_offset) & 7;
                //                if (map_terrain_exists_tile_in_radius_with_type(x, y, 1, 4, TERRAIN_ELEVATION))
                //                    image_id += image_id_from_group(GROUP_TERRAIN_ELEVATION_ROCK);
                //                else
                image_id = image_id_from_group(GROUP_TERRAIN_ORE_ROCK, image_id);
                map_image_set(grid_offset, image_id);
            }
        }
    }
}

void map_tiles_update_all_rocks(void) {
    map_tiles_foreach_map_tile(clear_rock_image);
    map_tiles_foreach_map_tile(set_ore_rock_image);
    map_tiles_foreach_map_tile(set_cliff_image);
    map_tiles_foreach_map_tile(set_rock_image);
}

static bool is_updatable_dune(int grid_offset) {
    return map_terrain_is(grid_offset, TERRAIN_DUNE) && !map_property_is_plaza_or_earthquake(tile2i(grid_offset))
           && !map_terrain_is(grid_offset, TERRAIN_ELEVATION | TERRAIN_ACCESS_RAMP);
}
static void clear_dune_image(int grid_offset) {
    if (is_updatable_dune(grid_offset)) {
        map_image_set(grid_offset, 0);
        map_property_set_multi_tile_size(grid_offset, 1);
        map_property_mark_draw_tile(grid_offset);
    }
}
static void set_dune_image(int grid_offset) {
    tile2i tile(grid_offset);
    // GROUP_TERRAIN_DUNE follows the same multi-tile layout as the rock groups:
    // 8 single-tile variants, then 4 2x2 variants (offset 8), then 2 3x3
    // variants (offset 12). Cluster painted dune tiles into the largest sprite
    // that fits, exactly like set_rock_image / set_ore_rock_image.
    if (is_updatable_dune(grid_offset)) {
        if (!map_image_at(grid_offset)) {
            if (map_terrain_all_tiles_in_area_are(tile, 3, TERRAIN_DUNE)
                && terrain_no_image_at(grid_offset, 3)) { // 3x3 dune
                int image_id = image_id_from_group(GROUP_TERRAIN_DUNE, 12 + (map_random_get(grid_offset) & 1));
                map_building_tiles_add(0, tile, 3, image_id, TERRAIN_DUNE);
            } else if (map_terrain_all_tiles_in_area_are(tile, 2, TERRAIN_DUNE)
                       && terrain_no_image_at(grid_offset, 2)) { // 2x2 dune
                int image_id = image_id_from_group(GROUP_TERRAIN_DUNE, 8 + (map_random_get(grid_offset) & 3));
                map_building_tiles_add(0, tile, 2, image_id, TERRAIN_DUNE);
            } else { // single-tile dune
                int image_id = image_id_from_group(GROUP_TERRAIN_DUNE, map_random_get(grid_offset) & 7);
                map_image_set(grid_offset, image_id);
            }
        }
    }
}
void map_tiles_update_all_dunes(void) {
    map_tiles_foreach_map_tile(clear_dune_image);
    map_tiles_foreach_map_tile(set_dune_image);
}

static void set_shrub_image(int grid_offset) {
    if (map_terrain_is(grid_offset, TERRAIN_SHRUB)
        && !map_terrain_is(grid_offset, TERRAIN_ELEVATION | TERRAIN_ACCESS_RAMP)) {
        map_image_set(grid_offset, image_id_from_group(GROUP_TERRAIN_SHRUB, (map_random_get(grid_offset) & 7)));
        map_property_set_multi_tile_size(grid_offset, 1);
        map_property_mark_draw_tile(grid_offset);
    }
}

void map_tiles_update_region_shrub(int x_min, int y_min, int x_max, int y_max) {
    map_tiles_foreach_region_tile(tile2i(x_min, y_min), tile2i(x_max, y_max), set_shrub_image);
}

static void remove_plaza_below_building(int grid_offset) {
    if (map_terrain_is(grid_offset, TERRAIN_ROAD) && map_property_is_plaza_or_earthquake(tile2i(grid_offset))) {
        if (map_terrain_is(grid_offset, TERRAIN_BUILDING))
            map_property_clear_plaza_or_earthquake(grid_offset);
    }
}
static void clear_plaza_image(int grid_offset) {
    if (map_terrain_is(grid_offset, TERRAIN_ROAD) && map_property_is_plaza_or_earthquake(tile2i(grid_offset))) {
        map_image_set(grid_offset, 0);
        map_property_set_multi_tile_size(grid_offset, 1);
        map_property_mark_draw_tile(grid_offset);
    }
}

static bool is_bare_plaza(int grid_offset) {
    // OG map_plaza_square_fits: road + plaza bit, no water/building/canal, no image yet.
    return map_terrain_is(grid_offset, TERRAIN_ROAD) && map_property_is_plaza_or_earthquake(tile2i(grid_offset))
           && !map_terrain_is(grid_offset, TERRAIN_WATER | TERRAIN_BUILDING | TERRAIN_CANAL)
           && !map_image_at(grid_offset);
}

static bool starts_plaza_square(int grid_offset) {
    return is_bare_plaza(grid_offset + GRID_OFFSET(1, 0)) && is_bare_plaza(grid_offset + GRID_OFFSET(0, 1))
           && is_bare_plaza(grid_offset + GRID_OFFSET(1, 1));
}

static void set_plaza_image(int grid_offset) {
    const tile2i tile(grid_offset);
    if (!map_terrain_is(tile, TERRAIN_ROAD) || !map_property_is_plaza_or_earthquake(tile) || map_image_at(tile)) {
        return;
    }

    const int base_image_id = building_static_params::get(BUILDING_PLAZA).base_img();
    if (starts_plaza_square(grid_offset)) {
        const int image_id = image_offset(base_image_id, (map_random_get(grid_offset) & 1) ? 7 : 6);
        map_building_tiles_add(0, tile, 2, image_id, TERRAIN_ROAD);
        return;
    }

    constexpr int single_tile_looks[] = {0, 2, 1};
    const int look = single_tile_looks[(tile.x() & 1) + (tile.y() & 1)];
    map_image_set(grid_offset, image_offset(base_image_id, look));
}

void map_tiles_update_all_plazas(void) {
    map_tiles_foreach_map_tile(remove_plaza_below_building);
    map_tiles_foreach_map_tile(clear_plaza_image);
    map_tiles_foreach_map_tile(set_plaza_image);
}

void map_tiles_update_region_canals(tile2i pmin, tile2i pmax) {
    map_tiles_foreach_region_tile(pmin, pmax, map_tiles_set_canal_image);
}

int map_tiles_set_canal(tile2i tile) {
    int grid_offset = tile.grid_offset();
    int tile_set = 0;
    
    if (!map_terrain_is(grid_offset, TERRAIN_CANAL)) {
        tile_set = 1;
    }

    map_terrain_add(grid_offset, TERRAIN_CANAL);
    map_property_clear_constructing(grid_offset);

    map_tiles_foreach_region_tile(tile.shifted(-1, -1), tile.shifted(1, 1), map_tiles_set_canal_image);
    return tile_set;
}

void map_tiles_update_all_roads() {
    map_tiles_foreach_map_tile(building_road::set_image);
}

void map_tiles_update_area_roads(int x, int y, int size) {
    map_tiles_foreach_region_tile_ex(tile2i(x - 1, y - 1), tile2i(x + size - 2, y + size - 2), building_road::set_image);
}

static void set_meadow_image(int grid_offset) {
    if (map_terrain_is(grid_offset, TERRAIN_MEADOW) && !map_terrain_is(grid_offset, FORBIDDEN_TERRAIN_MEADOW)) {
        int ph_grass = map_grasslevel_get(grid_offset);
        int meadow_density = 0;
        if (map_get_fertility(grid_offset, FERT_WITH_MALUS) > 70)
            meadow_density = 2;
        else if (map_get_fertility(grid_offset, FERT_WITH_MALUS) > 40)
            meadow_density = 1;

        int random = map_random_get(grid_offset) % 8;
        if (ph_grass == 0) { // for no grass at all
            if (meadow_density == 2)
                map_image_set(grid_offset, image_id_from_group(GROUP_TERRAIN_MEADOW_STATIC_INNER, random));
            else if (meadow_density == 0)
                map_image_set(grid_offset, image_id_from_group(GROUP_TERRAIN_MEADOW_STATIC_OUTER, random));
            else
                map_image_set(grid_offset, image_id_from_group(GROUP_TERRAIN_MEADOW_WITH_GRASS, 12));
        } else if (ph_grass == 12) { // for fully grown grass
            if (meadow_density == 2)
                map_image_set(grid_offset, image_id_from_group(GROUP_TERRAIN_MEADOW_STATIC_TALLGRASS, random));
            else
                map_image_set(grid_offset,
                  image_id_from_group(GROUP_TERRAIN_MEADOW_WITH_GRASS, 12 * meadow_density + ph_grass - 1));
        } else // for grass transitions
            map_image_set(grid_offset,
              image_id_from_group(GROUP_TERRAIN_MEADOW_WITH_GRASS, 12 * meadow_density + ph_grass - 1));

        map_property_set_multi_tile_size(grid_offset, 1);
        map_property_mark_draw_tile(grid_offset);
        map_canal_set(grid_offset, 0);
    }
}
void map_tiles_update_all_meadow(void) {
    map_tiles_foreach_map_tile(set_meadow_image);
}

void map_tiles_update_region_meadow(int x_min, int y_min, int x_max, int y_max) {
    map_tiles_foreach_region_tile(tile2i(x_min, y_min), tile2i(x_max, y_max), set_meadow_image);
}

static void update_marshland_image(int grid_offset) {
    if (map_terrain_is(grid_offset, TERRAIN_MARSHLAND)) { // there's no way to build anything on reed tiles, so... it's fine?
        const terrain_image img = map_image_context_get_reeds_transition(tile2i(grid_offset));
        int image_id = image_id_from_group(GROUP_TERRAIN_REEDS, 8 + img.group_offset + img.item_offset);

        if (!img.is_valid) { // if not edge, then it's a full reeds tile
            if (map_get_vegetation_growth(grid_offset) == 255)
                image_id = image_id_from_group(GROUP_TERRAIN_REEDS_GROWN, (map_random_get(grid_offset) & 7));
            else
                image_id = image_id_from_group(GROUP_TERRAIN_REEDS, (map_random_get(grid_offset) & 7));
        }
        map_image_set(grid_offset, image_id);
    }
}

void map_tiles_update_vegetation(int grid_offset) {
    if (map_terrain_is(grid_offset, TERRAIN_MARSHLAND)) {
        update_marshland_image(grid_offset);
    } else if (map_terrain_is(grid_offset, TERRAIN_TREE)) {
        map_tree_update_image(grid_offset);
    }
}

void map_tiles_upadte_all_marshland_tiles() {
    foreach_marshland_tile(update_marshland_image);
}

// the x and y are all GRID COORDS, not PIXEL COORDS
static void set_water_image(int grid_offset) {
    const terrain_image img = map_image_context_get_shore(tile2i(grid_offset));
    int image_id = image_id_from_group(GROUP_TERRAIN_WATER, img.group_offset + img.item_offset);
    tile2i tile(grid_offset);
    //if (GAME_ENV == ENGINE_ENV_C3 && map_terrain_exists_tile_in_radius_with_type(tile, 1, 2, TERRAIN_BUILDING)) {
    //    // fortified shore
    //    int base = image_id_from_group(GROUP_TERRAIN_WATER_SHORE);
    //    switch (img->group_offset) {
    //    case 8:
    //        image_id = base + 10;
    //        break;
    //    case 12:
    //        image_id = base + 11;
    //        break;
    //    case 16:
    //        image_id = base + 9;
    //        break;
    //    case 20:
    //        image_id = base + 8;
    //        break;
    //    case 24:
    //        image_id = base + 18;
    //        break;
    //    case 28:
    //        image_id = base + 16;
    //        break;
    //    case 32:
    //        image_id = base + 19;
    //        break;
    //    case 36:
    //        image_id = base + 17;
    //        break;
    //    case 50:
    //        image_id = base + 12;
    //        break;
    //    case 51:
    //        image_id = base + 14;
    //        break;
    //    case 52:
    //        image_id = base + 13;
    //        break;
    //    case 53:
    //        image_id = base + 15;
    //        break;
    //    }
    //}
    if (map_terrain_exists_tile_in_radius_with_type(tile, 1, 1, TERRAIN_FLOODPLAIN)
        && map_terrain_exists_tile_in_radius_with_exact(tile.x(), tile.y(), 1, 1, TERRAIN_GROUNDWATER)) {
        return;
    }
    map_image_set(grid_offset, image_id);
    map_property_set_multi_tile_size(grid_offset, 1);
    map_property_mark_draw_tile(grid_offset);
}

static void set_deepwater_image(int grid_offset) {
    const terrain_image img = map_image_context_get_river(tile2i(grid_offset));
    int image_id = image_id_from_group(GROUP_TERRAIN_DEEPWATER, img.group_offset + img.item_offset);
    map_image_set(grid_offset, image_id);
    map_property_set_multi_tile_size(grid_offset, 1);
    map_property_mark_draw_tile(grid_offset);
}

static void set_river_image(int grid_offset) {
    if (map_terrain_is(grid_offset, TERRAIN_WATER) && !map_terrain_is(grid_offset, TERRAIN_BUILDING)) {
        set_water_image(grid_offset);
    }

    if (map_terrain_is(grid_offset, TERRAIN_DEEPWATER)) {
        set_deepwater_image(grid_offset);
    }
}

static void set_river_3x3_tiles(int grid_offset) {
    tile2i point(grid_offset);
    map_tiles_foreach_region_tile(point.shifted(-1, -1), point.shifted(1, 1), set_river_image);
}

static void set_floodplain_edge_3x3_tiles(int grid_offset) {
    tile2i point(grid_offset);

    if (map_terrain_is(grid_offset, TERRAIN_FLOODPLAIN)) {
        map_tiles_foreach_region_tile(point.shifted(-1, -1), point.shifted(1, 1), set_floodplain_edges_image);
    }
}

void map_refresh_river_image_at(int grid_offset, bool force) {
    set_river_3x3_tiles(grid_offset);
    set_floodplain_edge_3x3_tiles(grid_offset);
    set_floodplain_land_tiles_image(grid_offset, force);
    building_road::set_image(tile2i(grid_offset));
    building_dike::set_image(tile2i(grid_offset));
    tile2i tile(grid_offset);
    map_tiles_update_region_canals(tile.shifted(-1, -1), tile.shifted(1, 1));
}

void map_tiles_river_refresh_entire(void) {
    foreach_river_tile(set_river_3x3_tiles);
    foreach_river_tile(set_floodplain_edge_3x3_tiles);
    foreach_river_tile_ex([] (tile2i tile) {
        set_floodplain_land_tiles_image(tile.grid_offset(), false);
    });
}

void map_tiles_river_refresh_region(int x_min, int y_min, int x_max, int y_max) {
    map_tiles_foreach_region_tile(tile2i(x_min, y_min), tile2i(x_max, y_max), set_river_3x3_tiles);
    map_tiles_foreach_region_tile(tile2i(x_min, y_min), tile2i(x_max, y_max), set_floodplain_edge_3x3_tiles);
    map_tiles_foreach_region_tile_ex(tile2i(x_min, y_min), tile2i(x_max, y_max), [] (tile2i tile) { 
        set_floodplain_land_tiles_image(tile.grid_offset(), false);
    });
    map_tiles_update_region_canals(tile2i(x_min - 1, y_min - 1), tile2i(x_max + 1, y_max + 1));
}

void map_tiles_set_water(int grid_offset) {
    map_terrain_add(grid_offset, TERRAIN_WATER);
    map_refresh_river_image_at(grid_offset, true);
}

static void set_rubble_image(int grid_offset) {
    if (map_terrain_is(grid_offset, TERRAIN_RUBBLE) && !map_terrain_is(grid_offset, FORBIDDEN_TERRAIN_RUBBLE)) {
        map_image_set(grid_offset, image_id_from_group(GROUP_TERRAIN_RUBBLE, (map_random_get(grid_offset) & 7)));
        map_property_set_multi_tile_size(grid_offset, 1);
        map_property_mark_draw_tile(grid_offset);
        map_canal_set(grid_offset, 0);
    }
}

void map_tiles_update_all_rubble(void) {
    map_tiles_foreach_map_tile(set_rubble_image);
}
void map_tiles_update_region_rubble(int x_min, int y_min, int x_max, int y_max) {
    map_tiles_foreach_region_tile(tile2i(x_min, y_min), tile2i(x_max, y_max), set_rubble_image);
}

static void clear_access_ramp_image(int grid_offset) {
    if (map_terrain_is(grid_offset, TERRAIN_ACCESS_RAMP)) {
        map_image_set(grid_offset, 0);
    }
}

static const int offsets_PH[4][6] = {
  {GRID_OFFSET(0, 1), GRID_OFFSET(1, 1), GRID_OFFSET(0, 0), GRID_OFFSET(1, 0), GRID_OFFSET(0, 2), GRID_OFFSET(1, 2)},
  {GRID_OFFSET(0, 0), GRID_OFFSET(0, 1), GRID_OFFSET(1, 0), GRID_OFFSET(1, 1), GRID_OFFSET(-1, 0), GRID_OFFSET(-1, 1)},
  {GRID_OFFSET(0, 0), GRID_OFFSET(1, 0), GRID_OFFSET(0, 1), GRID_OFFSET(1, 1), GRID_OFFSET(0, -1), GRID_OFFSET(1, -1)},
  {GRID_OFFSET(1, 0), GRID_OFFSET(1, 1), GRID_OFFSET(0, 0), GRID_OFFSET(0, 1), GRID_OFFSET(2, 0), GRID_OFFSET(2, 1)},
};

static int get_access_ramp_image_offset(tile2i tile) {
    if (!map_grid_is_inside(tile, 1))
        return -1;

    int base_offset = tile.grid_offset();
    int image_offset = -1;
    for (int dir = 0; dir < 4; dir++) {
        int right_tiles = 0;
        int height = -1;
        for (int i = 0; i < 6; i++) {
            int grid_offset = base_offset;

            grid_offset += offsets_PH[dir][i];

            if (i < 2) { // 2nd row
                if (map_terrain_is(grid_offset, TERRAIN_ELEVATION))
                    right_tiles++;

                height = map_elevation_at(grid_offset);
            } else if (i < 4) { // 1st row
                if (map_terrain_is(grid_offset, TERRAIN_ACCESS_RAMP) && map_elevation_at(grid_offset) < height) {
                    right_tiles++;
                }
            } else { // higher row beyond access ramp
                if (map_terrain_is(grid_offset, TERRAIN_ELEVATION)) {
                    if (map_elevation_at(grid_offset) != height)
                        right_tiles++;

                } else if (map_elevation_at(grid_offset) >= height)
                    right_tiles++;
            }
        }
        if (right_tiles == 6) {
            image_offset = dir;
            break;
        }
    }
    if (image_offset < 0)
        return -1;

    switch (map_view_orientation()) {
    case DIR_0_TOP_RIGHT:
        break;
    case DIR_6_TOP_LEFT:
        image_offset += 1;
        break;
    case DIR_4_BOTTOM_LEFT:
        image_offset += 2;
        break;
    case DIR_2_BOTTOM_RIGHT:
        image_offset += 3;
        break;
    }
    if (image_offset >= 4)
        image_offset -= 4;

    return image_offset;
}
// static void set_elevation_aqueduct_image(int grid_offset) {
//     if (map_aqueduct_at(grid_offset) <= 15 && !map_terrain_is(grid_offset, TERRAIN_BUILDING))
//         set_aqueduct_image(grid_offset);
// }
static void set_elevation_image(int grid_offset) {
    tile2i tile(grid_offset);
    if (map_terrain_is(grid_offset, TERRAIN_ACCESS_RAMP) && !map_image_at(grid_offset)) {
        int image_offset = get_access_ramp_image_offset(tile);
        if (image_offset < 0) {
            // invalid map: remove access ramp
            map_terrain_remove(grid_offset, TERRAIN_ACCESS_RAMP);
            map_property_set_multi_tile_size(grid_offset, 1);
            map_property_mark_draw_tile(grid_offset);
            if (map_elevation_at(grid_offset)) {
                map_terrain_add(grid_offset, TERRAIN_ELEVATION);
            } else {
                map_terrain_remove(grid_offset, TERRAIN_ELEVATION);
                map_image_set(grid_offset,
                  image_id_from_group(GROUP_TERRAIN_EMPTY_LAND, (map_random_get(grid_offset) & 7)));
            }
        } else {
            map_building_tiles_add(0, tile, 2, image_id_from_group(GROUP_TERRAIN_ACCESS_RAMP, image_offset),
              TERRAIN_ACCESS_RAMP);
        }
    }

    if (map_elevation_at(grid_offset) && !map_terrain_is(grid_offset, TERRAIN_ACCESS_RAMP)) {
        const terrain_image img = map_image_context_get_elevation(grid_offset, map_elevation_at(grid_offset));
        if (img.group_offset == 44) {
            map_terrain_remove(grid_offset, TERRAIN_ELEVATION);
            int terrain = map_terrain_get(grid_offset);
            if (!(terrain & TERRAIN_BUILDING)) {
                map_property_set_multi_tile_xy(grid_offset, 0, 0, 1);
                if (terrain & TERRAIN_SHRUB) {
                    map_image_set(grid_offset,
                      image_id_from_group(GROUP_TERRAIN_SHRUB, (map_random_get(grid_offset) & 7)));
                } else if (terrain & TERRAIN_TREE) {
                    map_image_set(grid_offset,
                      image_id_from_group(GROUP_TERRAIN_TREE, (map_random_get(grid_offset) & 7)));
                } else if (terrain & TERRAIN_ROAD)
                    building_road::set_road(tile);
                //                else if (terrain & TERRAIN_AQUEDUCT)
                //                    set_elevation_aqueduct_image(grid_offset);
                else if (terrain & TERRAIN_MEADOW)
                    map_image_set(grid_offset,
                      image_id_from_group(GROUP_TERRAIN_MEADOW_STATIC_OUTER, (map_random_get(grid_offset) & 3)));
                else
                    map_image_set(grid_offset,
                      image_id_from_group(GROUP_TERRAIN_EMPTY_LAND, (map_random_get(grid_offset) & 7)));
            }
        } else {
            map_property_set_multi_tile_xy(grid_offset, 0, 0, 1);
            map_terrain_add(grid_offset, TERRAIN_ELEVATION);
            map_image_set(grid_offset,
              image_id_from_group(GROUP_TERRAIN_ELEVATION, img.group_offset + img.item_offset));
        }
    }
}

void map_tiles_update_all_elevation(void) {
    int width = scenario_map_data()->width - 2;
    int height = scenario_map_data()->height - 2;

    map_tiles_foreach_region_tile(tile2i(0, 0), tile2i(width, height), clear_access_ramp_image);
    map_tiles_foreach_region_tile(tile2i(0, 0), tile2i(width, height), set_elevation_image);
}

void map_tiles_add_entry_exit_flags() {
    int entry_orientation;
    tile2i entry_point = scenario_map_data()->entry_point;
    if (entry_point.x() <= 5)
        entry_orientation = DIR_2_BOTTOM_RIGHT;
    else if (entry_point.y() <= 5)
        entry_orientation = DIR_4_BOTTOM_LEFT;
    else if (entry_point.x() > entry_point.y())
        entry_orientation = DIR_6_TOP_LEFT;
    else
        entry_orientation = DIR_0_TOP_RIGHT;

    int exit_orientation;
    tile2i exit_point = scenario_map_data()->exit_point;
    if (exit_point.x() <= 5)
        exit_orientation = DIR_6_TOP_LEFT;
    else if (exit_point.y() <= 5)
        exit_orientation = DIR_0_TOP_RIGHT;
    else if (exit_point.x() > exit_point.y())
        exit_orientation = DIR_2_BOTTOM_RIGHT;
    else
        exit_orientation = DIR_4_BOTTOM_LEFT;

    {
        int grid_offset = MAP_OFFSET(entry_point.x(), entry_point.y());
        tile2i flag_tile;
        for (int i = 1; i < 10; i++) {
            if (map_terrain_exists_clear_tile_in_radius(entry_point, 1, i, grid_offset, flag_tile)) {
                break;
            }
        }
        tile2i grid_offset_flag = city_map().set_entry_flag(flag_tile);
        map_terrain_add(grid_offset_flag, TERRAIN_ROCK);
        int orientation = (8 - map_view_orientation() + entry_orientation) % 8;
        map_image_set(grid_offset_flag, image_id_from_group(GROUP_TERRAIN_ENTRY_EXIT_FLAGS, orientation / 2));
    }

    {
        int grid_offset = MAP_OFFSET(exit_point.x(), exit_point.y());
        tile2i flag_tile;
        for (int i = 1; i < 10; i++) {
            if (map_terrain_exists_clear_tile_in_radius(exit_point, 1, i, grid_offset, flag_tile)) {
                break;
            }
        }
        tile2i grid_offset_flag = city_map().set_exit_flag(flag_tile);
        map_terrain_add(grid_offset_flag, TERRAIN_ROCK);
        int orientation = (8 - map_view_orientation() + exit_orientation) % 8;
        map_image_set(grid_offset_flag, image_id_from_group(GROUP_TERRAIN_ENTRY_EXIT_FLAGS, 4 + orientation / 2));
    }
}
static void remove_entry_exit_flag(tile2i& tile) {
    // re-calculate grid_offset_figure because the stored offset might be invalid
    map_terrain_remove(MAP_OFFSET(tile.x(), tile.y()), TERRAIN_ROCK);
}
void map_tiles_remove_entry_exit_flags(void) {
    remove_entry_exit_flag(city_map().entry_flag);
    remove_entry_exit_flag(city_map().exit_flag);
}

static tile2i find_flag_by_image(tile2i point, int first_image) {
    const int image = image_id_from_group(GROUP_TERRAIN_ENTRY_EXIT_FLAGS, first_image);
    if (image == IMAGE_ID_MISSING) {
        return tile2i::invalid;
    }
    const grid_area area = map_grid_get_area(point, 1, 9);
    for (int y = area.tmin_y; y <= area.tmax_y; y++) {
        for (int x = area.tmin_x; x <= area.tmax_x; x++) {
            const int shown = map_image_at(MAP_OFFSET(x, y));
            if (shown >= image && shown < image + 4) {
                return tile2i(x, y);
            }
        }
    }
    return tile2i::invalid;
}

void map_tiles_find_entry_exit_flags() {
    city_map().set_entry_flag(find_flag_by_image(scenario_map_data()->entry_point, 0));
    city_map().set_exit_flag(find_flag_by_image(scenario_map_data()->exit_point, 4));
}

static bool map_has_nonfull_grassland_in_radius(int x, int y, int size, int radius, int terrain) {
    grid_area area = map_grid_get_area(tile2i(x, y), size, radius);

    for (int yy = area.tmin_y, endy = area.tmax_y; yy <= endy; yy++) {
        for (int xx = area.tmin_x, endx = area.tmax_x; xx <= endx; xx++) {
            if (map_grasslevel_get(MAP_OFFSET(xx, yy)) < 12)
                return true;
        }
    }
    return false;
}

static void clear_empty_land_image(int grid_offset) {
    if (!map_terrain_is(grid_offset, TERRAIN_NOT_CLEAR)) {
        map_image_set(grid_offset, 0);
        map_property_set_multi_tile_size(grid_offset, 1);
        map_property_mark_draw_tile(grid_offset);
    }

    if (map_terrain_is(grid_offset, TERRAIN_FLOODPLAIN) && !map_terrain_is(grid_offset, TERRAIN_WATER)) {
        set_floodplain_land_tiles_image(grid_offset, false);
    } else if (map_terrain_exists_tile_in_radius_with_type(tile2i(grid_offset), 1, 1, TERRAIN_FLOODPLAIN)) {
        set_floodplain_edges_image(grid_offset);
    }
}
static void set_empty_land_image(int grid_offset, int size, int image_id) {
    int x = MAP_X(grid_offset);
    int y = MAP_Y(grid_offset);
    if (!map_grid_is_inside(tile2i(x, y), size))
        return;
    int index = 0;
    for (int dy = 0; dy < size; dy++) {
        for (int dx = 0; dx < size; dx++) {
            int grid_offset = MAP_OFFSET(x + dx, y + dy);
            map_terrain_remove(grid_offset, TERRAIN_CLEARABLE);
            map_building_set(grid_offset, 0);
            map_property_clear_constructing(grid_offset);
            map_property_set_multi_tile_size(grid_offset, 1);
            map_property_mark_draw_tile(grid_offset);
            map_image_set(grid_offset, image_offset(image_id, index));
            index++;
        }
    }
}
static void set_empty_land_pass1(int grid_offset) {
    // first pass: clear land with no grass
    if (!map_terrain_is(grid_offset, TERRAIN_NOT_CLEAR) && !map_image_at(grid_offset)) {
        int image_id;
        if (map_property_is_alternate_terrain(grid_offset))
            image_id = image_id_from_group(GROUP_TERRAIN_EMPTY_LAND_ALT);
        else
            image_id = image_id_from_group(GROUP_TERRAIN_EMPTY_LAND);
        if (is_clear(grid_offset, 4, TERRAIN_ALL, 1))
            set_empty_land_image(grid_offset, 4, image_offset(image_id, 42));
        else if (is_clear(grid_offset, 3, TERRAIN_ALL, 1))
            set_empty_land_image(grid_offset, 3, image_offset(image_id, 24 + 9 * (map_random_get(grid_offset) & 1)));
        else if (is_clear(grid_offset, 2, TERRAIN_ALL, 1))
            set_empty_land_image(grid_offset, 2, image_offset(image_id, 8 + 4 * (map_random_get(grid_offset) & 3)));
        else
            set_empty_land_image(grid_offset, 1, image_offset(image_id, map_random_get(grid_offset) & 7));
    }
}
static void set_empty_land_pass2(int grid_offset) {
    tile2i tile(grid_offset);
    // second pass:
    int ph_grass = map_grasslevel_get(grid_offset);
    if (!map_terrain_is(grid_offset, TERRAIN_NOT_CLEAR + TERRAIN_MEADOW) && ph_grass >= 0) {
        int image_base = image_id_from_group(GROUP_TERRAIN_GRASS_PH);
        if (ph_grass && ph_grass <= 11)
            return set_empty_land_image(grid_offset, 1,
              image_offset(image_base, ph_grass - 1 + 12 * (map_random_get(grid_offset) % 3)));
        else if (ph_grass == 12) {
            // check for non-clear terrain tiles in a radius around it
            int closest_radius_not_fullgrass = 3;
            if (map_terrain_exists_tile_in_radius_with_type(tile, 1, 1, TERRAIN_NOT_CLEAR + TERRAIN_MEADOW))
                closest_radius_not_fullgrass = 1;
            else if (map_terrain_exists_tile_in_radius_with_type(tile, 1, 2, TERRAIN_NOT_CLEAR + TERRAIN_MEADOW)
                     || map_has_nonfull_grassland_in_radius(tile.x(), tile.y(), 1, 1, TERRAIN_NOT_CLEAR + TERRAIN_MEADOW)) // for lower grass level transition
                closest_radius_not_fullgrass = 2;

            switch (closest_radius_not_fullgrass) {
            case 1: // one tile of distance
                return set_empty_land_image(grid_offset, 1,
                  image_offset(image_base, 36 + (map_random_get(grid_offset) % 12)));
            case 2: // two tiles of distance
                return set_empty_land_image(grid_offset, 1,
                  image_offset(image_base, 60 + (map_random_get(grid_offset) % 12)));
            default: // any other distance
                return set_empty_land_image(grid_offset, 1,
                  image_offset(image_base, 48 + (map_random_get(grid_offset) % 12))); // flat tiles
            }

        } else if (ph_grass >= 16) { // edges have special ids

            // todo: this doesn't work yet.....
            //            const terrain_image *img = map_image_context_get_grass_corners(grid_offset);
            //            if (img->is_valid) {
            //                int image_id = image_id_from_group(GROUP_TERRAIN_GRASS_PH_EDGES) + img->group_offset +
            //                img->item_offset; return set_empty_land_image(grid_offset, 1, image_id);
            //            }
            //            else
            //                return set_empty_land_image(grid_offset, 1, image_id_from_group(GROUP_TERRAIN_BLACK));

            // correct for city orientation the janky, hardcoded, but at least working way
            int tr_offset = ph_grass - 16;
            int orientation = map_view_orientation();
            if (tr_offset < 8) {
                if (tr_offset % 2 == 0) {
                    tr_offset -= orientation;
                    if (tr_offset < 0)
                        tr_offset += 8;
                } else {
                    tr_offset -= orientation;
                    if (tr_offset < 1)
                        tr_offset += 8;
                }
            } else {
                tr_offset -= orientation / 2;
                if (tr_offset < 8)
                    tr_offset += 4;
            }
            return set_empty_land_image(grid_offset, 1, image_id_from_group(GROUP_TERRAIN_GRASS_PH_EDGES, tr_offset));
        }
    }
}

void map_tiles_update_all_cleared_land() {
    map_tiles_foreach_map_tile(clear_empty_land_image);
}

void map_tiles_update_all_empty_land() {
    // foreach_map_tile(clear_empty_land_image);
    map_tiles_foreach_map_tile(set_empty_land_pass1);
    map_tiles_foreach_map_tile(set_empty_land_pass2);
    map_tiles_foreach_map_tile(set_floodplain_edge_3x3_tiles);
}

void map_tiles_update_region_empty_land(bool clear, tile2i tmin, tile2i tmax) {
    if (clear) {
        map_tiles_foreach_region_tile(tmin, tmax, clear_empty_land_image);
    }
    map_tiles_foreach_region_tile(tmin, tmax, set_empty_land_pass1);
    map_tiles_foreach_region_tile(tmin, tmax, set_empty_land_pass2);
    map_tiles_foreach_region_tile(tmin.shifted(-1, -1), tmax.shifted(1, 1), set_floodplain_edge_3x3_tiles);
}
