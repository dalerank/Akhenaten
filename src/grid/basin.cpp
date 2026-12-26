#include "basin.h"

#include "das/das_vm.h"
#include "grid/grid.h"
#include "grid/terrain.h"

flood_basin_rules_t DAS_CONFIG_TABLE(flood_basin_rules);

uint16_t map_basin_id_at(int grid_offset) {
    if (!map_grid_is_valid_offset(grid_offset)) {
        return 0;
    }
    const uint16_t id = (uint16_t)grids().get(e_grid_id::basin_id).get(grid_offset);
    return (id == BASIN_ID_VISITED) ? 0 : id;
}

bool map_basin_is_sealed_at(int grid_offset) {
    return map_basin_id_at(grid_offset) != 0;
}

uint16_t map_basin_adjacent_id(tile2i tile) {
    if (!map_grid_is_inside(tile, 1)) {
        return 0;
    }

    static const vec2i dirs8[8] = {
        vec2i(0, -1), vec2i(1, -1), vec2i(1, 0), vec2i(1, 1),
        vec2i(0, 1), vec2i(-1, 1), vec2i(-1, 0), vec2i(-1, -1),
    };

    auto basin_touching = [&](tile2i t) -> uint16_t {
        for (const vec2i &dir : dirs8) {
            tile2i next = t.shifted(dir.x, dir.y);
            if (!map_grid_is_inside(next, 1)) {
                continue;
            }
            const uint16_t id = map_basin_id_at(next);
            if (id != 0) {
                return id;
            }
        }
        return 0;
    };

    if (const uint16_t id = basin_touching(tile)) {
        return id;
    }

    if (!map_terrain_is(tile, TERRAIN_DIKE)) {
        return 0;
    }

    constexpr int MAX_DIKE_WALK = 48;
    int queue[MAX_DIKE_WALK];
    int qsize = 0;
    const int start = tile.grid_offset();
    queue[qsize++] = start;

    auto already_queued = [&](int offset) {
        for (int i = 0; i < qsize; i++) {
            if (queue[i] == offset) {
                return true;
            }
        }
        return false;
    };

    int head = 0;
    while (head < qsize) {
        tile2i cur(queue[head++]);
        for (const vec2i &dir : dirs8) {
            tile2i next = cur.shifted(dir.x, dir.y);
            if (!map_grid_is_inside(next, 1)) {
                continue;
            }
            if (const uint16_t id = map_basin_id_at(next)) {
                return id;
            }
            if (!map_terrain_is(next, TERRAIN_DIKE)) {
                continue;
            }
            const int next_offset = next.grid_offset();
            if (qsize >= MAX_DIKE_WALK || already_queued(next_offset)) {
                continue;
            }
            queue[qsize++] = next_offset;
        }
    }
    return 0;
}
