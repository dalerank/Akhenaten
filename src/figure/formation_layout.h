#pragma once

#include "figure/figure_type.h"
#include "figure/formation.h"
#include "core/config_reflect.h"
#include "core/point.h"
#include "core/svector.h"
#include "core/vec2i.h"

enum { FORMATION_LAYOUT_SPOTS = 16 };

struct formation_layout_row {
    e_formation_layout layout;
    xstring hint;
    svector<vec2i, FORMATION_LAYOUT_SPOTS> spots;
    svector<vec2i, FORMATION_LAYOUT_SPOTS> chariot_spots;
};
ANK_CONFIG_STRUCT(formation_layout_row, layout, hint, spots, chariot_spots)

struct formation_layouts_t {
    svector<formation_layout_row, FORMATION_LAYOUT_COUNT> rows;
};
ANK_CONFIG_STRUCT(formation_layouts_t, rows)

tile2i formation_layout_position(int layout, int index);
// OG military.c soldier_layout_offset: chariots (LEG_HEAVY) use wider tables for double-line.
tile2i formation_layout_position_for_figure(e_figure_type type, int layout, int index);
