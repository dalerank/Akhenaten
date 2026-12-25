#pragma once

#include "building/building.h"
#include "core/color.h"
#include "core/image_desc.h"
#include "core/svector.h"
#include "graphics/view/view.h"
#include "grid/bridge_grid.h"

#include <stdint.h>

struct bridge_part_draw_t {
    e_bridge_part part;
    uint8_t img;
    vec2i pos;
};

struct bridge_style_t {
    image_desc desc;
    svector<bridge_part_draw_t, BRIDGE_PART_MAX> parts;

    const bridge_part_draw_t* find(int part) const;
};

class building_low_bridge : public building_impl {
public:
    BUILDING_METAINFO(BUILDING_LOW_BRIDGE, building_low_bridge, building_impl)

    struct static_params : public building_static_params {
        uint8_t max_length = 0; // 0 → engine default (40)
        uint8_t min_length = 0; // 0 → engine default (2)
        svector<bridge_style_t, 4> styles;
    } BUILDING_STATIC_DATA_T;
};
ANK_CONFIG_STRUCT(building_low_bridge::static_params, max_length, min_length)

void city_draw_bridge(vec2i pixel, tile2i point, painter &ctx);
// Low-bridge frames (part 1–6). Offsets: the styles of low_bridge in bridges.das, by bridge_type.
void city_draw_bridge_tile(painter &ctx, int x, int y, int bridge_sprite_id, color color_mask, uint16_t bridge_type = 0);

int bridge_span_max_length(bool is_ship_bridge);
int bridge_span_min_length(bool is_ship_bridge);
