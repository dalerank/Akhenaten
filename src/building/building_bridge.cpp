#include "building_bridge.h"

#include "core/image_ids.h"
#include "grid/bridge_grid.h"
#include "grid/property.h"
#include "grid/sprite.h"
#include "grid/terrain.h"
#include "core/config_registry.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_low_bridge);

static const building_span_rule& bridge_span(bool is_ship_bridge) {
    return building_static_params::get(is_ship_bridge ? BUILDING_UNUSED_SHIP_BRIDGE_83 : BUILDING_LOW_BRIDGE).span;
}

int bridge_span_max_length(bool is_ship_bridge) {
    return bridge_span(is_ship_bridge).max_length;
}

int bridge_span_min_length(bool is_ship_bridge) {
    return bridge_span(is_ship_bridge).min_length;
}

const bridge_part_draw_t* bridge_style_t::find(int part) const {
    for (const bridge_part_draw_t& draw : parts) {
        if (draw.part == part) {
            return &draw;
        }
    }
    return nullptr;
}

static void enqueue_bridge_image(painter &ctx, int image_id, vec2i pixel, color color_mask) {
    auto& command = render_queue().push(ctx, render_command_t::ert_generic);
    command.image_id = image_id;
    command.pixel = pixel;
    command.mask = color_mask;
    command.scale = 1.f;
}

// C3 ship-bridge frames (7–12, 14–15). Sprite 13 is undrawn (Julius). Unused in Pharaoh menus.
static void city_draw_ship_bridge_tile(painter& ctx, int x, int y, int bridge_sprite_id, color color_mask) {
    int image_id = image_id_from_group(GROUP_BUILDING_BRIDGE);
    switch (bridge_sprite_id) {
    case 7:
        enqueue_bridge_image(ctx, image_id + 11, {x - 3, y - 50}, color_mask);
        break;
    case 8:
        enqueue_bridge_image(ctx, image_id + 6, {x - 1, y - 12}, color_mask);
        break;
    case 9:
        enqueue_bridge_image(ctx, image_id + 9, {x - 30, y - 12}, color_mask);
        break;
    case 10:
        enqueue_bridge_image(ctx, image_id + 8, {x - 23, y - 53}, color_mask);
        break;
    case 11:
        enqueue_bridge_image(ctx, image_id + 10, {x, y - 37}, color_mask);
        break;
    case 12:
        enqueue_bridge_image(ctx, image_id + 7, {x + 7, y - 38}, color_mask);
        break;
    case 14:
        enqueue_bridge_image(ctx, image_id + 13, {x, y - 38}, color_mask);
        break;
    case 15:
        enqueue_bridge_image(ctx, image_id + 12, {x + 7, y - 38}, color_mask);
        break;
    default:
        break;
    }
}

void city_draw_bridge(vec2i pixel, tile2i point, painter &ctx) {
    int grid_offset = point.grid_offset();
    if (!map_terrain_is(grid_offset, TERRAIN_WATER)) {
        map_bridge_tile_clear(grid_offset);
        map_sprite_clear_tile(grid_offset);
        return;
    }
    if (map_terrain_is(grid_offset, TERRAIN_BUILDING))
        return;
    color color_mask = 0;
    if (map_property_is_deleted(grid_offset))
        color_mask = COLOR_MASK_RED;

    city_draw_bridge_tile(ctx, pixel.x, pixel.y, map_bridge_part_at(grid_offset), color_mask,
                          map_bridge_type_at(grid_offset));
}

void city_draw_bridge_tile(painter &ctx, int x, int y, int bridge_sprite_id, color color_mask, uint16_t bridge_type) {
    if (bridge_sprite_id >= 7) {
        city_draw_ship_bridge_tile(ctx, x, y, bridge_sprite_id, color_mask);
        return;
    }

    const auto& styles = building_low_bridge::current_params().styles;
    if (bridge_type >= styles.size()) {
        return;
    }

    const bridge_style_t& style = styles[bridge_type];
    const bridge_part_draw_t* draw = style.find(bridge_sprite_id);
    if (!draw) {
        return;
    }

    enqueue_bridge_image(ctx, style.desc.tid() + draw->img, {x + draw->pos.x, y + draw->pos.y}, color_mask);
}
