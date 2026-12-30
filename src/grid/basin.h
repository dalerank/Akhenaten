#pragma once

#include "core/config_reflect.h"
#include "core/point.h"

#include <cstdint>

constexpr uint16_t BASIN_ID_VISITED = 0xFFFF;

struct flood_basin_rules_t {
    int min_area = 4;
    int max_area = 200;
    int max_dike_crest_run = 6;
    int farm_progress_bonus_pct = 15;
    int fertility_bonus_pct_perfect_flood = 12;
    int fertility_bonus_pct_no_flood = 22;
    int breach_min_tiles = 1;
    int breach_max_tiles = 3;
    int canal_hold_level = 5;
};
ANK_CONFIG_STRUCT(flood_basin_rules_t, min_area, max_area, max_dike_crest_run, farm_progress_bonus_pct,
  fertility_bonus_pct_perfect_flood, fertility_bonus_pct_no_flood, breach_min_tiles, breach_max_tiles, canal_hold_level)
extern flood_basin_rules_t flood_basin_rules;

uint16_t map_basin_id_at(int grid_offset);
inline uint16_t map_basin_id_at(tile2i tile) {
    return map_basin_id_at(tile.grid_offset());
}

bool map_basin_is_sealed_at(int grid_offset);
inline bool map_basin_is_sealed_at(tile2i tile) {
    return map_basin_is_sealed_at(tile.grid_offset());
}

uint16_t map_basin_adjacent_id(tile2i tile);
