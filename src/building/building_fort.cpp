#include "building/building_fort.h"

#include "city/city_buildings.h"
#include "core/console_command.h"
#include "core/hvector.h"
#include "figure/figure.h"
#include "figure/formation.h"
#include "figuretype/figure_soldier.h"
#include "graphics/view/lookup.h"
#include "graphics/view/view.h"
#include "grid/property.h"
#include "io/io_buffer.h"
#include "core/config_registry.h"
#include "widget/city/ornaments.h"
#include "widget/widget_city.h"

BUILDING_RUNTIME_DATA_IMPL(building_fort)
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_fort_charioteers);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_fort_archers);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_fort_infantry);
REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_fort_ground);

declare_console_command_p(force_fill_fort) {
    hvector<building_fort *, 4> forts;
    for (auto &bldg : city_buildings()) {
        building_fort *fort = bldg.dcast_fort();
        if (fort) {
            forts.push_back(fort);
        }
    }

    for (auto fort : forts) {
        formation* m = formations().get(fort->runtime_data().fid + 1);
        bool created_soldiers = false;
        for (int i = m->num_figures; i < m->max_figures; ++i) {
            figure *f = figure_create(m->figure_type, fort->base.tile.shifted(-1, -1), DIR_0_TOP_RIGHT);
            m->figures[i] = f->id;
            f->formation_id = m->id;
            f->formation_at_rest = 1;
            f->advance_action(ACTION_1_SOLDIER_GOING_TO_FORT);
            created_soldiers = true;
            m->num_figures++;
        }

        if (created_soldiers) {
            break;
        }
    }
}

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

void building_fort::bind_dynamic(io_buffer* iob) {
    auto &d = runtime_data();
    iob->bind(BIND_SIGNATURE_UINT16, &d.figure_type);
}

bool building_fort_ground::target_route_tile_blocked(int grid_offset) const {
    return false;
}
