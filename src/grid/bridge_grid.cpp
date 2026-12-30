#include "bridge_grid.h"
#include "grid/bridge_grid_chunks.h"

#include "grid/grid.h"
#include "grid/sprite.h"
#include "grid/terrain.h"
#include "io/io_buffer.h"
#include "core/config_registry.h"

const e_bridge_part_tokens_t ANK_CONFIG_ENUM(e_bridge_part_tokens);

int map_bridge_part_at(int grid_offset) {
    return grids().get(e_grid_id::bridge_part).get(grid_offset);
}

void map_bridge_part_set(int grid_offset, int value) {
    grids().get(e_grid_id::bridge_part).set(grid_offset, value);
}

uint16_t map_bridge_type_at(int grid_offset) {
    return (uint16_t)grids().get(e_grid_id::bridge_type).get(grid_offset);
}

void map_bridge_type_set(int grid_offset, uint16_t value) {
    grids().get(e_grid_id::bridge_type).set(grid_offset, value);
}

void map_bridge_tile_clear(int grid_offset) {
    grids().get(e_grid_id::bridge_part).set(grid_offset, 0);
    grids().get(e_grid_id::bridge_type).set(grid_offset, 0);
}

void map_bridge_grids_clear() {
    grids().get(e_grid_id::bridge_part).clear();
    grids().get(e_grid_id::bridge_type).clear();
}

void map_bridge_grids_backup() {
    grids().get(e_grid_id::bridge_part).copy_to(grids().get(e_grid_id::bridge_part_backup));
    grids().get(e_grid_id::bridge_type).copy_to(grids().get(e_grid_id::bridge_type_backup));
}

void map_bridge_grids_restore() {
    grids().get(e_grid_id::bridge_part_backup).copy_to(grids().get(e_grid_id::bridge_part));
    grids().get(e_grid_id::bridge_type_backup).copy_to(grids().get(e_grid_id::bridge_type));
}

void map_bridge_migrate_from_sprite() {
    int grid_offset = scenario_map_data()->start_offset;
    for (int y = 0; y < scenario_map_data()->height; y++, grid_offset += scenario_map_data()->border_size) {
        for (int x = 0; x < scenario_map_data()->width; x++, grid_offset++) {
            if (!map_terrain_is(grid_offset, TERRAIN_WATER)) {
                continue;
            }
            if (map_bridge_part_at(grid_offset) != 0) {
                continue;
            }
            const int sprite = map_sprite_animation_at(grid_offset);
            if (sprite >= 1 && sprite <= 15) {
                map_bridge_part_set(grid_offset, sprite);
                map_bridge_type_set(grid_offset, 0);
            }
        }
    }
}

// Both bridge grids default to empty: saves older than v171 keep bridges in the
// sprite grid, and map_bridge_migrate_from_sprite() rebuilds them during post_load.