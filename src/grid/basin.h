#pragma once

#include "grid/point.h"

#include <cstdint>

constexpr uint16_t BASIN_ID_VISITED = 0xFFFF;

uint16_t map_basin_id_at(int grid_offset);
inline uint16_t map_basin_id_at(tile2i tile) {
    return map_basin_id_at(tile.grid_offset());
}

bool map_basin_is_sealed_at(int grid_offset);
inline bool map_basin_is_sealed_at(tile2i tile) {
    return map_basin_is_sealed_at(tile.grid_offset());
}

uint16_t map_basin_adjacent_id(tile2i tile);
