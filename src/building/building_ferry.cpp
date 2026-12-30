#include "building/building_ferry.h"

#include "building/construction/build_planner.h"
#include "city/city_buildings.h"
#include "city/city_figures.h"
#include "das/das_vm.h"
#include "figure/route.h"
#include "game/game_config.h"
#include "grid/building.h"
#include "grid/grid.h"
#include "grid/road_access.h"
#include "grid/terrain.h"
#include "grid/water.h"
#include "core/script_native.h"

#include <cstring>

REPLICATE_STATIC_PARAMS_FROM_CONFIG(building_ferry);
BUILDING_RUNTIME_DATA_IMPL(building_ferry)

namespace {

    bool ferry_remake() {
        return game_features::gameplay_change_ferry_remake.to_bool();
    }

    building_ferry* ferry_of(building* b) {
        return (b && b->is_valid()) ? b->dcast_ferry() : nullptr;
    }

} // namespace

static int __ferry_partner_id(int bid) {
    building_ferry* ferry = ferry_of(building_get(bid));
    building* partner = ferry ? ferry->partner() : nullptr;
    return partner ? partner->id : 0;
}
ANK_FUNCTION(__ferry_partner_id);

bool building_ferry::target_route_tile_blocked(int grid_offset) const {
    return false;
}

bool building_ferry::draw_ornaments_and_animations_height(painter& ctx, vec2i point, tile2i tile, color color_mask) {
    return true;
}

void building_ferry::bind_dynamic(io_buffer* iob) {
    auto& d = runtime_data();
    uint8_t link_stored = d.linked_building_id != FERRY_LINK_UNKNOWN;
    iob->bind____skip(85);
    iob->bind(BIND_SIGNATURE_UINT8, &link_stored);
    iob->bind(BIND_SIGNATURE_INT16, &d.linked_building_id);
    if (!link_stored) {
        d.linked_building_id = FERRY_LINK_UNKNOWN;
    }
    iob->bind____skip(1);
    iob->bind(BIND_SIGNATURE_INT32, &base.tiles[0]);
    iob->bind(BIND_SIGNATURE_INT32, &base.tiles[1]);
}

building* building_ferry::partner() {
    if (ferry_remake()) {
        const int nearest = das_vm().script_call("nearest_ferry_landing", {bvariant((int32_t)id())}).as_int32();
        return nearest > 0 ? building_get(nearest) : nullptr;
    }
    if (linked_building_id() <= 0) {
        return nullptr;
    }
    building* other = building_get(linked_building_id());
    return ferry_of(other) ? other : nullptr;
}

void building_ferry::update_routes() {
    das_vm().script_call("update_ferry_routes");
}

void building_ferry::placement_cancel(build_planner& p) {
    if (p.ferry_placement == FERRY_PLACEMENT_FIRST_PLACED) {
        building* first = building_get(p.ferry_first);
        if (ferry_of(first)) {
            first->state = BUILDING_STATE_DELETED_BY_PLAYER;
        }
    }
    p.ferry_placement = FERRY_PLACEMENT_NONE;
}

tile2i building_ferry::dock_tile() const {
    if (base.tiles[0] > 0) {
        tile2i dock(base.tiles[0]);
        if (map_terrain_is(dock, TERRAIN_WATER)) {
            return dock;
        }
    }

    water_access_tiles fpoints = map_water_get_access_points(base, get_orientation(), 1);
    if (fpoints.point_a.valid()) {
        return fpoints.point_a;
    }
    return fpoints.point_b;
}

bool building_ferry::queue_is_full() const {
    // OG ring_queue: full at capacity - 1
    return runtime_data().queue_count >= FERRY_QUEUE_CAPACITY - 1;
}

int building_ferry::queue_size() const {
    return runtime_data().queue_count;
}

bool building_ferry::queue_contains(figure_id fid) const {
    const auto &d = runtime_data();
    for (int i = 0; i < d.queue_count; i++) {
        int idx = (d.queue_head + i) % FERRY_QUEUE_CAPACITY;
        if (d.queue[idx] == fid) {
            return true;
        }
    }
    return false;
}

bool building_ferry::queue_push(figure_id fid) {
    if (queue_is_full() || fid <= 0) {
        return false;
    }
    auto &d = runtime_data();
    int idx = (d.queue_head + d.queue_count) % FERRY_QUEUE_CAPACITY;
    d.queue[idx] = fid;
    d.queue_count++;
    return true;
}

figure_id building_ferry::queue_pop() {
    auto &d = runtime_data();
    if (d.queue_count <= 0) {
        return 0;
    }
    figure_id fid = d.queue[d.queue_head];
    d.queue[d.queue_head] = 0;
    d.queue_head = (d.queue_head + 1) % FERRY_QUEUE_CAPACITY;
    d.queue_count--;
    return fid;
}

void building_ferry::queue_reset() {
    auto &d = runtime_data();
    d.queue_head = 0;
    d.queue_count = 0;
    memset(d.queue, 0, sizeof(d.queue));
}

int building_ferry::route_find_partner_on_path(const figure &f, building *ferry) {
    building* partner = ferry->dcast_ferry() ? ferry->dcast_ferry()->partner() : nullptr;
    if (!partner || f.routing_path_id <= 0) {
        return 2;
    }

    int grid_offset = f.tile.grid_offset();
    for (int i = f.routing_path_current_tile; i < f.routing_path_length; i++) {
        if (map_building_at(grid_offset) == partner->id) {
            if (ferry->num_workers > 0 && partner->num_workers > 0) {
                return 1;
            }
            return 0;
        }
        int dir = figure_route_get_direction(f.routing_path_id, i);
        if (dir < 0 || dir > 7) {
            break;
        }
        grid_offset += map_grid_direction_delta(dir);
        if (!map_grid_is_valid_offset(grid_offset)) {
            break;
        }
    }
    return 2;
}

bool building_ferry::try_enter_ferry(figure &f) {
    if (f.action_state == f.dcast()->ferry_wait_action()) {
        return true;
    }

    building* other = partner();
    const int found = route_find_partner_on_path(f, &base);
    if (found == 1 && other) {
        if (!queue_is_full() && num_workers() > 0 && other->num_workers > 0) {
            if (!queue_push(f.id)) {
                f.route_remove();
                f.direction = DIR_FIGURE_REROUTE;
                f.action_state = f.dcast()->ferry_reroute_action();
                return true;
            }
            f.action_state_before_attack = (uint8_t)f.action_state;
            f.action_state = f.dcast()->ferry_wait_action();
            f.wait_ticks = 0;
            f.route_remove();
            if (figure *boat = base.get_figure(BUILDING_SLOT_BOAT)) {
                boat->wait_ticks = 0;
            }
            return true;
        }

        f.route_remove();
        tile2i road = map_closest_road_within_radius(base.tile, base.size, 2);
        if (road.valid()) {
            f.map_figure_remove();
            f.tile = road;
            f.previous_tile = road;
            f.map_figure_add();
        }
        f.action_state = f.dcast()->ferry_reroute_action();
        f.direction = DIR_FIGURE_REROUTE;
        return true;
    }

    if (found == 2) {
        // Partner not on remaining path: keep walking (up to a few tiles in OG).
        return false;
    }

    f.direction = DIR_FIGURE_REROUTE;
    return true;
}

bool figure_is_queued_for_ferry(figure_id fid) {
    figure *f = figure_get(fid);
    if (!f || !f->is_alive()) {
        return true;
    }
    if (f->action_state == f->dcast()->ferry_ride_action()
        || f->action_state != f->dcast()->ferry_wait_action()) {
        return true;
    }

    bool found = false;
    buildings_valid_do([&](building &b) {
        if (found || b.type != BUILDING_FERRY) {
            return;
        }
        auto *ferry = b.dcast_ferry();
        if (ferry && ferry->queue_contains(fid)) {
            found = true;
        }
    });
    return found;
}
