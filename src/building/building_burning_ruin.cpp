#include "building_burning_ruin.h"
#include "city/city_maintenance.h"
#include "core/xvalue.h"

#include "game/undo.h"
#include "city/city.h"
#include "city/city_buildings.h"
#include "core/random.h"
#include "core/profiler.h"
#include "grid/building_tiles.h"
#include "grid/terrain.h"
#include "grid/building.h"
#include "grid/grid.h"
#include "grid/random.h"
#include "scenario/scenario.h"
#include "grid/road_access.h"
#include "grid/routing/routing.h"
#include "js/js_register.h"

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_burning_ruin);

tile2i building_burning_ruin::can_be_accessed() {
    int base_offset = tile().grid_offset();
    offsets_array offsets;
    map_grid_adjacent_offsets(1, offsets);
    for (const auto &tile_delta: offsets) {
        int grid_offset = base_offset + tile_delta;

        if (road_tile_valid_access(grid_offset)
            || (city_buildings().at(grid_offset)->type == BUILDING_BURNING_RUIN
                && city_buildings().at(grid_offset)->fire_duration <= 0)) {
            return tile2i(grid_offset);
        }
    }

    return tile2i::invalid;
}

std::pair<int, tile2i> building_burning_ruin::get_closest_from(tile2i tile, int max_distance) {
    std::vector<building *> burning_ruins;
    buildings_valid_do([&burning_ruins] (building &b) {
        if (!(b.state == BUILDING_STATE_VALID || b.state == BUILDING_STATE_MOTHBALLED || b.has_plague)) {
            return;
        }

        if (b.has_figure(3)) {
            return;
        }

        burning_ruins.push_back(&b);
    }, BUILDING_BURNING_RUIN);

    std::sort(burning_ruins.begin(), burning_ruins.end(), [&tile] (auto &lhs, auto &rhs) {
        int lhs_dist = calc_maximum_distance(tile, lhs->tile);
        int rhs_dist = calc_maximum_distance(tile, rhs->tile);
        return (lhs_dist < rhs_dist);
    });

    bool distances_known = false;
    for (const auto& b : burning_ruins) {
        if (calc_maximum_distance(tile, b->tile) > max_distance + 1) {
            break;
        }
        grid_tiles adjacent = map_grid_get_tiles(b, 1);
        for (const auto& t : adjacent) {
            const bool reached
              = distances_known ? routing().distance(t) != 0 : routing().citizen_can_travel_over_land(tile, t);
            if (reached) {
                return {b->id, t};
            }
            distances_known = true;
        }
    }

    return { 0, tile2i(-1, -1) };
}

// NOTE! burning_ruin cant call on_place(), so all preparing actions should
// be executed in on_create()
void building_burning_ruin::on_create(int orientation) {
    building_impl::on_create(orientation);
    base.fire_duration = RUIN_BURN_DAYS + 1 - initial_burned_days(base);
    base.state = BUILDING_STATE_VALID;

    const uint8_t random = map_random_get(tile()) & (current_params().fire_animations - 1);
    xstring anim_name; anim_name.printf("fire%d", random);
    set_animation(anim_name);

    xstring base_name; base_name.printf("base%d", random);
    int img_id = anim(base_name).first_img();
    map_building_tiles_add(id(), tile(), base.size, img_id, TERRAIN_BUILDING);
}

void building_burning_ruin::on_tick(bool refresh_only) {
    building_impl::on_tick(refresh_only);

    if (base.state == BUILDING_STATE_RUBBLE) {
        return;
    }

    if (base.fire_duration <= 0) {
        base.state = BUILDING_STATE_RUBBLE;
        map_building_tiles_set_rubble(id(), tile(), size());
    }
}

void building_burning_ruin::update_animation() {
    base.play_animation = base.fire_duration > 0;
    es(__func__);
}

bool building_burning_ruin::target_route_tile_blocked(int grid_offset) const {
    return (state() != BUILDING_STATE_RUBBLE);
}

xspan<uint16_t> building_burning_ruin::get_all() {
    auto& ruins = xvalue<burning_ruins_t>::ref().ids;
    return make_span(ruins.data(), ruins.size());
}

bool building_burning_ruin::update() {
    if (base.state == BUILDING_STATE_RUBBLE) {
        return true;
    }

    if (base.fire_duration < 0) {
        return true;
    }

    --base.fire_duration;
    if (base.fire_duration <= 0) {
        game_undo_disable();
        base.state = BUILDING_STATE_RUBBLE;
        map_building_tiles_set_rubble(id(), tile(), size());
        return true;
    }

    if (base.has_plague) {
        return false;
    }

    const int burned_days = RUIN_BURN_DAYS + 1 - base.fire_duration;
    const int spread_check_mask = (scenario().climate == CLIMATE_DESERT) ? 3 : 7;
    if (burned_days & spread_check_mask) {
        return false;
    }

    random_generate_next();
    if ((base.map_random_7bit & 3) != (random_short() & 3)) {
        return false;
    }

    const int fire_spread_direction = city_maintenance().fire_spread_direction;
    int dir1 = ((fire_spread_direction - 1) + 8) % 8;
    int dir2 = (fire_spread_direction + 1) % 8;

    int directions[] = {fire_spread_direction, dir1, dir2};
    for (const auto &dir : directions) {
        int grid_offset = tile().grid_offset();
        int next_building_id = map_building_at(grid_offset + map_grid_direction_delta(dir));
        if (!next_building_id) {
            continue;
        }
        building* next = building_get(next_building_id);
        if (!next->fire_proof && !next->main()->is_monument()) {
            next->destroy_by_fire();
            return true;
        }
    }

    return false;
}
