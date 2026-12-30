#include "building_bandstand.h"

#include "building/building.h"
#include "construction/build_planner.h"
#include "city/city.h"
#include "game/resource.h"
#include "grid/property.h"
#include "grid/image.h"
#include "grid/building.h"
#include "grid/building_tiles.h"
#include "grid/orientation.h"
#include "io/gamefiles/lang.h"
#include "game/game_config.h"
#include "widget/city/ornaments.h"
#include "widget/city/flat_draw.h"
#include "grid/routing/routing_grids.h"
#include "core/profiler.h"

#include "core/config_registry.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_bandstand);

namespace parts {
    xstring stand_sn_n("stand_sn_n");
    xstring stand_sn_s("stand_sn_s");
    xstring stand_we_w("stand_we_w");
    xstring stand_we_e("stand_we_e");
    xstring musician_sn("musician_sn");
    xstring musician_we("musician_we");
    xstring booth("booth");
}

bool building_bandstand::get_route_citizen_land_type(int grid_offset, int &land_result) const {
    if (map_terrain_is(grid_offset, TERRAIN_ROAD)) {
        land_result = CITIZEN_0_ROAD;
        return true;
    }

    land_result = CITIZEN_N1_BLOCKED;
    return true;
}

bool building_bandstand::target_route_tile_blocked(int grid_offset) const {
    return false;
}

void building_bandstand::preview::collect_site(build_planner& planer, tile2i end) const {
    int orientation = 0;
    planer.site_blocked = !map_venue_ghost_orientation(end, e_venue_mode_bandstand, &orientation);
    planer.site_orientation = orientation;
}

void building_bandstand::preview::ghost_preview(build_planner &planer, painter &ctx, tile2i start, tile2i end, vec2i pixel) const {
    const auto &params = building_static_params::get(planer.build_type);
    const int orientation = planer.site_orientation;
    const bool can_build = !planer.site_blocked;

    if (!can_build) {
        for (int i = 0; i < params.building_size * params.building_size; i++) {
            ghost_draw::draw_ground_tile(ctx, pixel + VIEW_OFFSETS[i], COLOR_MASK_RED);
        }
    } else {
        int square_id = params.first_img(animkeys().square);
        for (int i = 0; i < params.building_size * params.building_size; i++) {
            const int x = ((i % params.building_size) - (i / params.building_size)) * 30;
            const int y = ((i % params.building_size) + (i / params.building_size)) * 15;
            ghost_draw::draw_ground_isometric(ctx, square_id + i, pixel + vec2i{x, y}, COLOR_MASK_GREEN);
        }

        switch (orientation / 2) {
        case 0:
            ghost_draw::draw_building_ghost(ctx, params.first_img(parts::stand_sn_n), pixel, COLOR_MASK_GREEN);
            ghost_draw::draw_building_ghost(ctx, params.first_img(parts::stand_sn_s), pixel + vec2i{-30, 15},
              COLOR_MASK_GREEN);
            ghost_draw::draw_building_ghost(ctx, params.first_img(parts::booth), pixel + vec2i{60, 30},
              COLOR_MASK_GREEN);
            break;
        case 1:
            ghost_draw::draw_building_ghost(ctx, params.first_img(parts::stand_we_w), pixel + vec2i{30, 15},
              COLOR_MASK_GREEN);
            ghost_draw::draw_building_ghost(ctx, params.first_img(parts::stand_we_e), pixel + vec2i{60, 30},
              COLOR_MASK_GREEN);
            ghost_draw::draw_building_ghost(ctx, params.first_img(parts::booth), pixel + vec2i{0, 60},
              COLOR_MASK_GREEN);
            break;
        case 2:
            ghost_draw::draw_building_ghost(ctx, params.first_img(parts::stand_sn_n), pixel + vec2i{-30, 15},
              COLOR_MASK_GREEN);
            ghost_draw::draw_building_ghost(ctx, params.first_img(parts::stand_sn_s), pixel + vec2i{-60, 30},
              COLOR_MASK_GREEN);
            ghost_draw::draw_building_ghost(ctx, params.first_img(parts::booth), pixel + vec2i{0, 60},
              COLOR_MASK_GREEN);
            break;
        case 3:
            ghost_draw::draw_building_ghost(ctx, params.first_img(parts::stand_we_w), pixel, COLOR_MASK_GREEN);
            ghost_draw::draw_building_ghost(ctx, params.first_img(parts::stand_we_e), pixel + vec2i{30, 15},
              COLOR_MASK_GREEN);
            ghost_draw::draw_building_ghost(ctx, params.first_img(parts::booth), pixel + vec2i{-60, 30},
              COLOR_MASK_GREEN);
            break;
        }
    }
}

bool building_bandstand::force_draw_flat_tile(painter &ctx, tile2i tile, vec2i pixel, color mask) {
    OZZY_PROFILER_FUNCTION()
    xstring imgs[] = { parts::booth, parts::stand_sn_n, parts::stand_sn_s, parts::stand_we_e, parts::stand_we_w };
    int image_id = map_image_at(tile);
    const auto it = std::find_if(std::begin(imgs), std::end(imgs), [&] (auto &p) { return first_img(p) == image_id; });
    return (it == std::end(imgs));
}

bool building_bandstand::force_draw_height_tile(painter &ctx, tile2i tile, vec2i pixel, color mask) {
    OZZY_PROFILER_FUNCTION()

    if (city_flat_should_flatten_building(base)) {
        return false;
    }

    xstring imgs[] = {parts::booth, parts::stand_sn_n, parts::stand_sn_s, parts::stand_we_e, parts::stand_we_w};
    int image_id = map_image_at(tile);
    const auto it = std::find_if(std::begin(imgs), std::end(imgs), [&] (auto &p) { return first_img(p) == image_id; });
    if (it != std::end(imgs)) {
        auto& command = render_queue().push_sub(ctx, render_command_t::ert_drawtile_full);
        command.image_id = image_id;
        command.pixel = pixel;
        command.mask = mask;
    }
    return false;
}

void building_bandstand::draw_shows_musicians(painter &ctx, vec2i pixel, tile2i tile, int direction, color color_mask) {
    if (direction < 0) {
        return;
    }

    auto &d = runtime_data();
    if (!d.musician_visited) {
        return;
    }

    building* next_tile = base.next();
    const xstring& anim_key = (direction == 0) ? parts::musician_sn : parts::musician_we;
    base.anims[musician_anim] = anim(anim_key);

    draw_normal_anim(ctx, base.anims[musician_anim], pixel, tile, color_mask);
}

void building_bandstand::draw_shows_juggler(painter &ctx, vec2i pixel, tile2i tile, int direction, color color_mask) {
    auto &d = runtime_data();
    if (!d.juggler_visited) {
        return;
    }

    if (map_image_at(tile) != first_img(parts::booth)) {
        return;
    }

    base.anims[juggler_anim] = anim(animkeys().juggler);
    draw_normal_anim(ctx, base.anims[juggler_anim], pixel, tile, color_mask);
}

bool building_bandstand::draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i tile, color mask) {
    const bool is_deleted = drawing_building_as_deleted(&base) || map_property_is_deleted(tile);
    int color_mask = is_deleted ? COLOR_MASK_RED : COLOR_MASK_NONE;

    const int direction = (map_image_at(tile) == first_img(parts::stand_sn_n)) ? 1 :
                          (map_image_at(tile) == first_img(parts::stand_we_e)) ? 0 : -1;

    draw_shows_juggler(ctx, point, tile, direction, color_mask);
    draw_shows_musicians(ctx, point, tile, direction, color_mask);

    return false;
}
