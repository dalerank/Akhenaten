#include "sprite.h"
#include "grid/sprite_chunks.h"
#include "io/io_buffer.h"

#include "grid/grid.h"


int map_sprite_animation_at(int grid_offset) {
    return grids().get(e_grid_id::sprite).get(grid_offset);
}
void map_sprite_animation_set(int grid_offset, int value) {
    grids().get(e_grid_id::sprite).set(grid_offset, value);
}

void map_sprite_clear_tile(int grid_offset) {
    grids().get(e_grid_id::sprite).set(grid_offset, 0);
}
void map_sprite_clear(void) {
    grids().get(e_grid_id::sprite).clear();
}

void map_sprite_backup(void) {
    grids().get(e_grid_id::sprite).copy_to(grids().get(e_grid_id::sprite_backup));
}
void map_sprite_restore(void) {
    grids().get(e_grid_id::sprite_backup).copy_to(grids().get(e_grid_id::sprite));
}
