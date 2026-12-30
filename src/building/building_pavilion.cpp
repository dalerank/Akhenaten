#include "building/building_pavilion.h"

#include "widget/city/ornaments.h"
#include "city/city.h"
#include "construction/build_planner.h"
#include "grid/image.h"
#include "grid/building.h"
#include "grid/orientation.h"
#include "grid/building_tiles.h"
#include "grid/routing/routing_grids.h"

#include "core/config_registry.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_pavilion);

bool building_pavilion::get_route_citizen_land_type(int grid_offset, int &land_result) const {
    if (map_terrain_is(grid_offset, TERRAIN_ROAD)) {
        land_result = CITIZEN_0_ROAD;
        return true;
    }

    land_result = CITIZEN_N1_BLOCKED;
    return true;
}

bool building_pavilion::target_route_tile_blocked(int grid_offset) const {
    return false;
}

void building_pavilion::preview::collect_site(build_planner& planer, tile2i end) const {
    int orientation = 0;
    planer.site_blocked = !map_venue_ghost_orientation(end, e_venue_mode_pavilion, &orientation);
    planer.site_orientation = orientation;
}

void building_pavilion::preview::ghost_preview(build_planner &planer, painter &ctx, tile2i start, tile2i end, vec2i pixel) const {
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
        int stand_sn_n = params.first_img(animkeys().stand_sn_n);
        int stand_sn_s = params.first_img(animkeys().stand_sn_s);
        int booth = params.first_img(animkeys().booth);
        int stand = params.base_img();
        const auto &preview_conf = current_params().preview_dir[orientation];

        ghost_draw::draw_building_ghost(ctx, stand, pixel + preview_conf.stand, COLOR_MASK_GREEN);
        ghost_draw::draw_building_ghost(ctx, stand_sn_n + preview_conf.stand_b_img, pixel + preview_conf.stand_b,
          COLOR_MASK_GREEN);
        ghost_draw::draw_building_ghost(ctx, stand_sn_s + preview_conf.stand_e_img, pixel + preview_conf.stand_e,
          COLOR_MASK_GREEN);
        ghost_draw::draw_building_ghost(ctx, booth, pixel + preview_conf.booth, COLOR_MASK_GREEN);
    }
}

void building_pavilion::update_sprite_anims() {
    register_sprite_anim(anim(animkeys().dancer));
    register_sprite_anim(anim(animkeys().musician_sn));
    register_sprite_anim(anim(animkeys().musician_we));
    register_sprite_anim(anim(animkeys().juggler));
}

bool building_pavilion::draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i tile, color color_mask) {
    auto &d = runtime_data();
    if (d.dancer_visited && map_image_at(tile) == base_img()) {
        const animation_t &ranim = anim(animkeys().dancer);
        building_draw_normal_anim(ctx, point, &base, tile, ranim, color_mask);
    }

    if (d.musician_visited) {
        if (map_image_at(tile) == first_img(animkeys().stand_sn_s)) {
            const animation_t &ranim = anim(animkeys().musician_sn);
            building_draw_normal_anim(ctx, point, &base, tile, ranim, color_mask);
        } else if (map_image_at(tile) == first_img(animkeys().stand_sn_e)) {
            const animation_t &ranim = anim(animkeys().musician_we);
            building_draw_normal_anim(ctx, point, &base, tile, ranim, color_mask);
        }
    }

    if (d.juggler_visited && map_image_at(tile) == first_img(animkeys().booth)) {
        const animation_t &ranim = anim(animkeys().juggler);
        building_draw_normal_anim(ctx, point, &base, tile, ranim, color_mask);
    }

    return true;
}
