#include "building_industry_office.h"

#include "building/construction/build_planner.h"
#include "game/localization.h"
#include "graphics/text.h"
#include "graphics/view/view.h"
#include "core/config_registry.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_industry_office);

namespace {
constexpr int k_size = 2;
} // namespace

void building_industry_office::draw_placeholder(painter &ctx, color color_mask) const {
    const color mask = color_mask ? color_mask : COLOR_MASK_GREEN;
    for (int dy = 0; dy < k_size; dy++) {
        for (int dx = 0; dx < k_size; dx++) {
            tile2i t = tile().shifted(dx, dy);
            vec2i px = ctx.view->lookup_tile_to_pixel(t);
            draw_colored_tile(ctx, px, mask);
        }
    }
}


void building_industry_office::draw_postrender_effects(painter& ctx, vec2i point, tile2i tile, color color_mask) {
    if (tile != this->tile()) {
        return;
    }
    vec2i label = ctx.view->lookup_tile_to_pixel(this->tile());
    text_draw_centered(localization().text_from_key("#building_industry_office_label"), label.x - 10, label.y + 24, 80,
      FONT_SMALL_PLAIN, COLOR_WHITE);
}

bool building_industry_office::force_draw_flat_tile(painter &ctx, tile2i tile, vec2i pixel, color mask) {
    const color draw_mask = mask ? mask : COLOR_MASK_GREEN;
    draw_colored_tile(ctx, pixel, draw_mask);
    return true;
}

bool building_industry_office::draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i tile, color color_mask) {
    draw_placeholder(ctx, color_mask);
    return true;
}
