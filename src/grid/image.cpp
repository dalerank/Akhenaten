#include "graphics/image.h"
#include "core/draw_phase.h"

#include "graphics/animation.h"
#include "grid/point.h"
#include "io/io_buffer.h"
#include "grid/grid.h"
#include "image.h"
#include "grid/image_chunks.h"


int map_image_at(int grid_offset) {
    return (int)grids().get(e_grid_id::image).get(grid_offset);
}

bool map_image_all_ids_in_area_are(tile2i tile, int size, int image_id) {
    if (!map_grid_is_inside(tile, size))
        return false;

    for (int dy = 0; dy < size; dy++) {
        for (int dx = 0; dx < size; dx++) {
            int grid_offset = tile.shifted(dx, dy).grid_offset();
            if (map_image_at(grid_offset) != image_id)
                return false;
        }
    }
    return true;
}

int map_image_alt_at(int grid_offset) {
    return (int)grids().get(e_grid_id::image_alt).get(grid_offset);
}

void map_image_set(int grid_offset, int image_id) {
    draw_phase::check_write("map_image_set");
    grids().get(e_grid_id::image).set(grid_offset, image_id);
}

void map_image_set(tile2i tile, const animation_t &anim) {
    draw_phase::check_write("map_image_set");
    const int image_id = anim.first_img();
    grids().get(e_grid_id::image).set(tile.grid_offset(), image_id);
}

void map_image_alt_set(int grid_offset, int image_id, int alpha) {
    if (alpha == -1) {
        int current = map_image_alt_at(grid_offset);
        alpha = (current >> 24) & 0xff;
    }
    if (image_id < 0) {
        image_id = map_image_alt_at(grid_offset);
    }
    uint32_t value = (image_id & 0x00ffffff) | (((uint32_t)alpha) << 24);
    grids().get(e_grid_id::image_alt).set(grid_offset, value);
}

void map_image_backup() {
    grids().get(e_grid_id::image).copy_to(grids().get(e_grid_id::image_backup));
}
void map_image_restore() {
    grids().get(e_grid_id::image_backup).copy_to(grids().get(e_grid_id::image));
}
void map_image_restore_at(int grid_offset) {
    grids().get(e_grid_id::image).set(grid_offset, grids().get(e_grid_id::image_backup).get(grid_offset));
}

void map_image_clear(void) {
    grids().get(e_grid_id::image).clear();
    grids().get(e_grid_id::image_alt).clear();
}

void map_image_init_edges() {
    int width = scenario_map_data()->width;
    int height = scenario_map_data()->height;
    //    map_grid_size(&width, &height);
    for (int x = 1; x < width; x++) {
        grids().get(e_grid_id::image).set(MAP_OFFSET(x, height), 1);
    }
    for (int y = 1; y < height; y++) {
        grids().get(e_grid_id::image).set(MAP_OFFSET(width, y), 2);
    }
    grids().get(e_grid_id::image).set(MAP_OFFSET(0, height), 3);
    grids().get(e_grid_id::image).set(MAP_OFFSET(width, 0), 4);
    grids().get(e_grid_id::image).set(MAP_OFFSET(width, height), 5);
}

static int image_shift = 0;
void set_image_grid_correction_shift(int shift) {
    image_shift = shift;
}

static uint32_t fix_img_index(int grid_offset, uint32_t index) {
    if (index >= 15600 && index <= 15616) {
        if (index == 15600 || index == 15601) {
            return 15063;
        }
        return 15063 + index - 15602;
    }

    return index;
}

static void fix_incorrect_tiles_img() {
    for (int grid_offset = 0; grid_offset < GRID_SIZE_TOTAL; grid_offset++) {
        int64_t nv = grids().get(e_grid_id::image).get(grid_offset) - image_shift;
        nv = fix_img_index(grid_offset, nv);
        grids().get(e_grid_id::image).set(grid_offset, nv);
    }
}

void map_image_fix_icorrect_tiles() {
    fix_incorrect_tiles_img();
}
