#include "building_booth.h"

#include "building/building.h"
#include "construction/build_planner.h"
#include "game/resource.h"
#include "io/gamefiles/lang.h"
#include "game/game_config.h"
#include "grid/building_tiles.h"
#include "grid/property.h"
#include "grid/building.h"
#include "grid/image.h"
#include "widget/city/ornaments.h"
#include "widget/city/flat_draw.h"
#include "grid/routing/routing_grids.h"
#include "core/config_registry.h"
#include "core/profiler.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_booth);

bool building_booth::get_route_citizen_land_type(int grid_offset, int &land_result) const {
    if (map_terrain_is(grid_offset, TERRAIN_ROAD)) {
        land_result = CITIZEN_0_ROAD;
        return true;
    }

    land_result = CITIZEN_N1_BLOCKED;
    return true;
}

bool building_booth::target_route_tile_blocked(int grid_offset) const {
    return false;
}

void building_booth::update_sprite_anims() {
    register_sprite_anim(anim(animkeys().juggler));
}

bool building_booth::draw_ornaments_and_animations_height(painter &ctx, vec2i point, tile2i tile, color mask) {
    int color_mask = 0;
    if (drawing_building_as_deleted(&base) || map_property_is_deleted(tile)) {
        color_mask = COLOR_MASK_RED;
    }

    int grid_offset = tile.grid_offset();
    auto &d = runtime_data();
    if (d.juggler_visited && map_image_at(grid_offset) == first_img(animkeys().booth)) {
        const animation_t &anim = this->anim(animkeys().juggler);
        building_draw_normal_anim(ctx, point, &base, tile, anim, color_mask);
    }
    return true;
}

bool building_booth::force_draw_flat_tile(painter &ctx, tile2i tile, vec2i pixel, color mask) {
    OZZY_PROFILER_FUNCTION()
    int image_id = map_image_at(tile);
    return (first_img(animkeys().booth)!= image_id);
}

bool building_booth::force_draw_height_tile(painter &ctx, tile2i tile, vec2i pixel, color mask) {
    OZZY_PROFILER_FUNCTION()

    // Flat view: plaza stays via force_draw_flat; do not re-lift booth with full tile.
    if (city_flat_should_flatten_building(base)) {
        return false;
    }

    int image_id = map_image_at(tile);
    if (first_img(animkeys().booth) == image_id) {
        auto& command = render_queue().push_sub(ctx, render_command_t::ert_drawtile_full);
        command.image_id = image_id;
        command.pixel = pixel;
        command.mask = mask;
    }

    return false;
}
