#pragma once

#include "core/animation.h"
#include "core/point.h"

struct garden_looks_t {
    animations_t variants1;
    animations_t variants2;
    animations_t variants3;
};
ANK_CONFIG_STRUCT(garden_looks_t, variants1, variants2, variants3)

void map_tiles_gardens_clear_all();
void map_tiles_gardens_update_all();
void map_tiles_gardens_determine();
void map_tiles_garden_set(tile2i tile, int value);
int map_tiles_garden_decay_update(tile2i tile, int delta);
bool map_garden_fits(tile2i tile);