#include "property.h"
#include "core/draw_phase.h"
#include "grid/property_chunks.h"
#include "io/io_buffer.h"

#include "grid/random.h"

enum e_tile_prop {
    BIT_SIZES = 0x0f,
    BIT_NO_SIZES = 0xf0,
    BIT_CONSTRUCTION = 0x10,
    BIT_NO_CONSTRUCTION = 0xef,
    BIT_ALTERNATE_TERRAIN = 0x20,
    BIT_DELETED = 0x40,
    BIT_NO_DELETED = 0xbf,
    BIT_PLAZA_OR_EARTHQUAKE = 0x80,
    BIT_NO_PLAZA = 0x7f,
    BIT_NO_CONSTRUCTION_AND_DELETED = 0xaf,
    EDGE_MASK_X = 0x7,
    EDGE_MASK_Y = 0x38,
    EDGE_MASK_XY = 0x3f,
    EDGE_LEFTMOST_TILE = 0x40,
    EDGE_NO_LEFTMOST_TILE = 0xbf,
    EDGE_NATIVE_LAND = 0x80,
    EDGE_NO_NATIVE_LAND = 0x7f,
};


static int edge_for(int x, int y) {
    return 8 * y + x;
}

int map_property_is_draw_tile(int grid_offset) {
    return map_grid_get(grids().get(e_grid_id::edge), grid_offset) & EDGE_LEFTMOST_TILE;
}
void map_property_mark_draw_tile(int grid_offset) {
    map_grid_or(grids().get(e_grid_id::edge), grid_offset, EDGE_LEFTMOST_TILE);
}
void map_property_clear_draw_tile(int grid_offset) {
    map_grid_and(grids().get(e_grid_id::edge), grid_offset, ~EDGE_LEFTMOST_TILE);
}
int map_property_is_native_land(int grid_offset) {
    return map_grid_get(grids().get(e_grid_id::edge), grid_offset) & EDGE_NATIVE_LAND;
}

void map_property_mark_native_land(int grid_offset) {
    map_grid_or(grids().get(e_grid_id::edge), grid_offset, EDGE_NATIVE_LAND);
}
void map_property_clear_all_native_land(void) {
    map_grid_and_all(grids().get(e_grid_id::edge), EDGE_NO_NATIVE_LAND);
}

int map_property_multi_tile_xy(int grid_offset) {
    return map_grid_get(grids().get(e_grid_id::edge), grid_offset) & EDGE_MASK_XY;
}
int map_property_multi_tile_x(int grid_offset) {
    return map_grid_get(grids().get(e_grid_id::edge), grid_offset) & EDGE_MASK_X;
}
int map_property_multi_tile_y(int grid_offset) {
    return map_grid_get(grids().get(e_grid_id::edge), grid_offset) & EDGE_MASK_Y;
}

int map_property_is_multi_tile_xy(int grid_offset, int x, int y) {
    return (map_grid_get(grids().get(e_grid_id::edge), grid_offset) & EDGE_MASK_XY) == edge_for(x, y);
}
void map_property_set_multi_tile_xy(int grid_offset, int x, int y, int is_draw_tile) {
    map_grid_set(grids().get(e_grid_id::edge), grid_offset, edge_for(x, y) | (is_draw_tile ? EDGE_LEFTMOST_TILE : 0));
}
void map_property_clear_multi_tile_xy(int grid_offset) {
    // only keep native land marker
    map_grid_and(grids().get(e_grid_id::edge), grid_offset, EDGE_NATIVE_LAND);
}
int map_property_multi_tile_size(int grid_offset) {
    auto bfield = map_grid_get(grids().get(e_grid_id::bitfields), grid_offset);
    int field = bfield & BIT_SIZES;

    field += 1;

    if (field >= 1 || field <= 6)
        return field;

    return 1;
}

void map_property_set_multi_tile_size(int grid_offset, int size) {
    map_grid_and(grids().get(e_grid_id::bitfields), grid_offset, BIT_NO_SIZES);

    size = std::clamp(size, 1, 6);

    map_grid_or(grids().get(e_grid_id::bitfields), grid_offset, size - 1);
}

void map_property_init_alternate_terrain(void) {
    int map_width = scenario_map_data()->width;
    int map_height = scenario_map_data()->height;
    //    int map_width, map_height;
    //    map_grid_size(&map_width, &map_height);
    for (int y = 0; y < map_height; y++) {
        for (int x = 0; x < map_width; x++) {
            int grid_offset = MAP_OFFSET(x, y);
            if (map_random_get(grid_offset) & 1)
                map_property_set_alternate_terrain(grid_offset);
        }
    }
}
int map_property_is_alternate_terrain(int grid_offset) {
    return map_grid_get(grids().get(e_grid_id::bitfields), grid_offset) & BIT_ALTERNATE_TERRAIN;
}
void map_property_set_alternate_terrain(int grid_offset) {
    map_grid_or(grids().get(e_grid_id::bitfields), grid_offset, BIT_ALTERNATE_TERRAIN);
}

int map_property_is_plaza_or_earthquake(tile2i tile) {
    return map_grid_get(grids().get(e_grid_id::bitfields), tile) & BIT_PLAZA_OR_EARTHQUAKE;
}

int map_property_get(int grid_offset) {
    return map_grid_get(grids().get(e_grid_id::bitfields), grid_offset);
}

void map_property_mark_plaza_or_earthquake(int grid_offset) {
    map_grid_or(grids().get(e_grid_id::bitfields), grid_offset, BIT_PLAZA_OR_EARTHQUAKE);
}
void map_property_clear_plaza_or_earthquake(int grid_offset) {
    map_grid_and(grids().get(e_grid_id::bitfields), grid_offset, BIT_NO_PLAZA);
}

int map_property_is_constructing(int grid_offset) {
    return map_grid_get(grids().get(e_grid_id::bitfields), grid_offset) & BIT_CONSTRUCTION;
}
void map_property_mark_constructing(int grid_offset) {
    draw_phase::check_write("map_property_mark_constructing");
    map_grid_or(grids().get(e_grid_id::bitfields), grid_offset, BIT_CONSTRUCTION);
}

void map_property_clear_constructing(int grid_offset) {
    draw_phase::check_write("map_property_clear_constructing");
    map_grid_and(grids().get(e_grid_id::bitfields), grid_offset, BIT_NO_CONSTRUCTION);
}

int map_property_is_deleted(int grid_offset) {
    return map_grid_get(grids().get(e_grid_id::bitfields), grid_offset) & BIT_DELETED;
}

void map_property_mark_deleted(int grid_offset) {
    draw_phase::check_write("map_property_mark_deleted");
    map_grid_or(grids().get(e_grid_id::bitfields), grid_offset, BIT_DELETED);
}
void map_property_clear_deleted(int grid_offset) {
    draw_phase::check_write("map_property_clear_deleted");
    map_grid_and(grids().get(e_grid_id::bitfields), grid_offset, BIT_NO_DELETED);
}
void map_property_clear_constructing_and_deleted(void) {
    draw_phase::check_write("map_property_clear_constructing_and_deleted");
    map_grid_and_all(grids().get(e_grid_id::bitfields), BIT_NO_CONSTRUCTION_AND_DELETED);
}
void map_property_clear(void) {
    map_grid_clear(grids().get(e_grid_id::bitfields));
    map_grid_clear(grids().get(e_grid_id::edge));
}

void map_property_backup(void) {
    map_grid_copy(grids().get(e_grid_id::bitfields), grids().get(e_grid_id::bitfields_backup));
    map_grid_copy(grids().get(e_grid_id::edge), grids().get(e_grid_id::edge_backup));
}

void map_property_restore(void) {
    map_grid_copy(grids().get(e_grid_id::bitfields_backup), grids().get(e_grid_id::bitfields));
    map_grid_copy(grids().get(e_grid_id::edge_backup), grids().get(e_grid_id::edge));
}

uint8_t map_bitfield_get(int grid_offset) {
    return map_grid_get(grids().get(e_grid_id::bitfields), grid_offset);
}
uint8_t map_edge_get(int grid_offset) {
    return map_grid_get(grids().get(e_grid_id::edge), grid_offset);
}