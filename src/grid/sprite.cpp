#include "sprite.h"
#include "grid/sprite_chunks.h"
#include "io/io_buffer.h"

#include "grid/grid.h"


int map_sprite_animation_at(int grid_offset) {
    return map_grid_get(grids().get(e_grid_id::sprite), grid_offset);
}
void map_sprite_animation_set(int grid_offset, int value) {
    map_grid_set(grids().get(e_grid_id::sprite), grid_offset, value);
}

void map_sprite_clear_tile(int grid_offset) {
    map_grid_set(grids().get(e_grid_id::sprite), grid_offset, 0);
}
void map_sprite_clear(void) {
    map_grid_clear(grids().get(e_grid_id::sprite));
}

void map_sprite_backup(void) {
    map_grid_copy(grids().get(e_grid_id::sprite), grids().get(e_grid_id::sprite_backup));
}
void map_sprite_restore(void) {
    map_grid_copy(grids().get(e_grid_id::sprite_backup), grids().get(e_grid_id::sprite));
}
