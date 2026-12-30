#pragma once

#include "core/point.h"
#include "core/config_reflect.h"

struct desirability_t {
    struct influence_t {
        int size = 0;
        int value = 0;
        int step = 0;
        int step_size = 0;
        int radius = 0;
    };

    struct env_influence_t {
        influence_t plaza;
        influence_t earthquake;
        influence_t garden;
        influence_t rubble;
    } env_influence;

    void update_terrain();
    void clear_map();
    void update();
    void update_buildings();

    void add_to_terrain_at_distance(tile2i tile, int size, int distance, int desirability);
    void add_to_terrain(tile2i tile, int size, int desirability, int step, int step_size, int range);
    int get(int grid_offset);
    inline int get(tile2i tile) { return get(tile.grid_offset()); }
    int get_max(tile2i tile, int size);
    int get_avg(tile2i tile, int size);
};
ANK_CONFIG_STRUCT(desirability_t::influence_t, size, value, step, step_size, radius)
ANK_CONFIG_STRUCT(desirability_t::env_influence_t, plaza, earthquake, garden, rubble)
ANK_CONFIG_STRUCT(desirability_t, env_influence)

desirability_t& desirability();