#include "building/building_fort.h"

#include "graphics/view/lookup.h"
#include "graphics/view/view.h"
#include "grid/property.h"
#include "widget/city/ornaments.h"
#include "widget/widget_city.h"

bool building_fort::draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i tile, color color_mask) {
    if (map_property_is_draw_tile(tile.grid_offset())) {
        int mask = drawing_building_as_deleted(&base) ? COLOR_MASK_RED : 0;
        const auto &ranim = anim(animkeys().picture);

        auto& command = render_queue().push(ctx, render_command_t::ert_generic);
        command.image_id = ranim.first_img();
        command.pixel = point + ranim.pos;
        command.mask = color_mask;
        command.use_sort_pixel = true;
        command.sort_pixel = point + vec2i{ 0, 1 };
        command.set_location(SOURCE_LOCATION);

        tile2i ftile = tile.shifted(3, 0);
        vec2i offset = ctx.view->lookup_tile_to_pixel(ftile);
        screen_city().draw_figures(offset, ftile, ctx);

        ftile = tile.shifted(3, -1);
        offset = ctx.view->lookup_tile_to_pixel(ftile);
        screen_city().draw_figures(offset, ftile, ctx);

        ftile = tile.shifted(3, -2);
        offset = ctx.view->lookup_tile_to_pixel(ftile);
        screen_city().draw_figures(offset, ftile, ctx);
    }

    return true;
}
