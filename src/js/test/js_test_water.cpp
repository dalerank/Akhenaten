#include "js/test/js_test_common.h"

#include "building/building.h"
#include "building/building_dock.h"
#include "building/building_ferry.h"
#include "building/building_fishing_wharf.h"
#include "building/building_shipyard.h"
#include "building/building_storage_yard.h"
#include "city/city_fishing_points.h"
#include "city/city_figures.h"
#include "city/object_info.h"
#include "core/xstring.h"
#include "das/das_vm.h"
#include "empire/trader_handler.h"
#include "figure/figure.h"
#include "figure/figure_impl.h"
#include "figure/formation.h"
#include "figure/route.h"
#include "figuretype/figure_plagued_citizen.h"
#include "figuretype/figure_trader_ship.h"
#include "game/resource.h"
#include "grid/figure.h"
#include "grid/grid.h"
#include "grid/road_access.h"
#include "grid/routing/routing.h"
#include "grid/terrain.h"
#include "grid/water.h"
#include "scenario/scenario.h"

#include <algorithm>
#include <array>
#include <cstring>

static void __test_shipyard_set_water_access_to_figure(int bid, int fid) {
    building* b = building_get(bid);
    figure* f = figure_get(fid);
    auto* shipyard = b ? b->dcast_shipyard() : nullptr;
    if (shipyard && f && f->is_alive()) {
        shipyard->set_water_access_tiles({f->tile, f->tile});
    }
}
ANK_FUNCTION_2(__test_shipyard_set_water_access_to_figure);

static void __test_set_scenario_river_points(int entry_x, int entry_y, int exit_x, int exit_y) {
    scenario().map.river_entry_point = (entry_x < 0 || entry_y < 0) ? tile2i::invalid : tile2i(entry_x, entry_y);
    scenario().map.river_exit_point = (exit_x < 0 || exit_y < 0) ? tile2i::invalid : tile2i(exit_x, exit_y);
}
ANK_FUNCTION_4(__test_set_scenario_river_points);

static void __test_make_deep_water(int x, int y) {
    map_terrain_add(tile2i(x, y), TERRAIN_WATER | TERRAIN_DEEPWATER);
}
ANK_FUNCTION_2(__test_make_deep_water);

static int __test_shipyard_queue_ship(int bid, int fid) {
    return shipyard_repair_queues().queue_ship((figure_id)fid, (building_id)bid) ? 1 : 0;
}
ANK_FUNCTION_2(__test_shipyard_queue_ship);

static int __test_shipyard_is_reparing(int bid) {
    building_shipyard* shipyard = building_get(bid)->dcast_shipyard();
    return (shipyard && shipyard->runtime_data().reparing) ? 1 : 0;
}
ANK_FUNCTION_1(__test_shipyard_is_reparing);

static int __test_shipyard_repair_fid(int bid) {
    building_shipyard* shipyard = building_get(bid)->dcast_shipyard();
    return shipyard ? (int)shipyard->runtime_data().repair_fid : 0;
}
ANK_FUNCTION_1(__test_shipyard_repair_fid);

static void __test_make_floodplain_water(int x, int y) {
    map_terrain_add(tile2i(x, y), TERRAIN_WATER | TERRAIN_FLOODPLAIN);
}
ANK_FUNCTION_2(__test_make_floodplain_water);

static void __test_clear_scenario_fishing_points() {
    scenario().fishing_points.assign(MAX_FISH_POINTS, tile2i::invalid);
}
ANK_FUNCTION(__test_clear_scenario_fishing_points);

static void __test_set_scenario_fishing_point(int index, int x, int y) {
    if (index < 0 || index >= MAX_FISH_POINTS) {
        return;
    }
    if ((int)scenario().fishing_points.size() <= index) {
        scenario().fishing_points.resize(index + 1, tile2i::invalid);
    }
    scenario().fishing_points[index] = tile2i(x, y);
}
ANK_FUNCTION_3(__test_set_scenario_fishing_point);

static void __test_fishing_points_create() {
    city_fishing_points().create();
}
ANK_FUNCTION(__test_fishing_points_create);

static void __test_fishing_points_clear() {
    city_fishing_points().clear();
}
ANK_FUNCTION(__test_fishing_points_clear);

static int __test_figure_on_map_grid(int fid) {
    figure* f = figure_get(fid);
    if (!f || f->id <= 0) {
        return 0;
    }
    int guard = 0;
    for (int id = map_figure_id_get(f->tile); id > 0 && guard < MAX_FIGURES;
      id = figure_get(id)->next_figure, guard++) {
        if (id == fid) {
            return 1;
        }
    }
    return 0;
}
ANK_FUNCTION_1(__test_figure_on_map_grid);

static int __test_fishing_wharf_spawn_figure(int bid) {
    building* b = building_get(bid);
    auto* wharf = (b && b->is_valid()) ? b->dcast_fishing_wharf() : nullptr;
    if (!wharf) {
        return -1;
    }
    b->has_road_access = true;
    if (!b->road_access.valid()) {
        b->road_access = b->tile;
    }
    if (b->road_network_id <= 0) {
        b->road_network_id = 1;
    }
    if (b->distance_from_entry <= 0) {
        b->distance_from_entry = 1;
    }
    const int before = wharf->get_figures_number(FIGURE_CART_PUSHER);
    wharf->spawn_figure();
    return wharf->get_figures_number(FIGURE_CART_PUSHER) - before;
}
ANK_FUNCTION_1(__test_fishing_wharf_spawn_figure);

static int __test_fishing_wharf_fish_caught(int bid) {
    building* b = building_get(bid);
    auto* wharf = (b && b->is_valid()) ? b->dcast_fishing_wharf() : nullptr;
    return wharf ? wharf->runtime_data().fish_caught : -1;
}
ANK_FUNCTION_1(__test_fishing_wharf_fish_caught);

static void __test_fishing_wharf_set_fish_caught(int bid, int value) {
    building* b = building_get(bid);
    auto* wharf = (b && b->is_valid()) ? b->dcast_fishing_wharf() : nullptr;
    if (!wharf) {
        return;
    }
    wharf->runtime_data().fish_caught = (uint8_t)value;
}
ANK_FUNCTION_2(__test_fishing_wharf_set_fish_caught);

static figure* test_ferry_boat(int fid) {
    figure* f = figure_get(fid);
    return f && f->is_alive() && f->type == FIGURE_FERRY_BOAT ? f : nullptr;
}

static int __test_ferry_boat_passenger_count(int boat_fid) {
    constexpr int passengers_offset = 24;
    constexpr int passenger_slots = 4;
    const figure* f = figure_get(boat_fid);
    if (!f || f->type != FIGURE_FERRY_BOAT) {
        return -1;
    }
    figure_id passengers[passenger_slots];
    memcpy(passengers, (const uint8_t*)f->runtime_data + passengers_offset, sizeof(passengers));
    return passenger_slots - (int)std::count(std::begin(passengers), std::end(passengers), 0);
}
ANK_FUNCTION_1(__test_ferry_boat_passenger_count);

static void __test_ferry_boat_sink(int boat_fid) {
    figure* f = figure_get(boat_fid);
    if (f && f->type == FIGURE_FERRY_BOAT && (f->is_alive() || f->state == FIGURE_STATE_DYING)) {
        f->dcast()->kill();
    }
}
ANK_FUNCTION_1(__test_ferry_boat_sink);

static building_dock* dock_from_bid(int bid) {
    building* b = building_get(bid);
    return b ? b->dcast_dock() : nullptr;
}

static int __test_dock_trade_ship(int bid) {
    auto* dock = dock_from_bid(bid);
    return dock ? dock->runtime_data().trade_ship : -1;
}
ANK_FUNCTION_1(__test_dock_trade_ship);

static void __test_dock_set_trade_ship(int bid, int ship_id) {
    if (auto* dock = dock_from_bid(bid)) {
        dock->runtime_data().trade_ship = (figure_id)ship_id;
    }
}
ANK_FUNCTION_2(__test_dock_set_trade_ship);

static bool __test_dock_accepts_any_goods(int bid) {
    auto* dock = dock_from_bid(bid);
    return dock && dock->accepts_any_goods();
}
ANK_FUNCTION_1(__test_dock_accepts_any_goods);

/** Test/helper: unweighted any-match count for up to 3 partner goods (0 = unused). */
int __test_dock_match_score(int bid, int r0, int r1, int r2) {
    auto b = dock_from_bid(bid);
    if (!b) {
        return -1;
    }
    int accepted = 0;
    for (int r : {r0, r1, r2}) {
        accepted += r > RESOURCE_NONE && r < RESOURCES_MAX && b->is_trade_accepted((e_resource)r) ? 1 : 0;
    }
    return accepted;
}
ANK_FUNCTION_4(__test_dock_match_score)

bool __test_dock_any_match(int bid, int r0, int r1, int r2) {
    return __test_dock_match_score(bid, r0, r1, r2) > 0;
}
ANK_FUNCTION_4(__test_dock_any_match)

static void __test_trade_ship_set_city(int ship_id, int city_id) {
    if (auto* ship = figure_get<figure_trade_ship>(ship_id)) {
        ship->runtime_data().empire_city = empire_city_handle{(uint8_t)city_id};
    }
}
ANK_FUNCTION_2(__test_trade_ship_set_city);

#include "city/city_floods.h"
#include "core/random.h"

static void __test_random_set_state(int iv1, int iv2) {
    random_TEMP_SET_DEBUG((uint32_t)iv1, (uint32_t)iv2);
}
ANK_FUNCTION_2(__test_random_set_state);

static int __test_random_iv1() {
    return (int)random_data_struct()->iv1;
}
ANK_FUNCTION(__test_random_iv1);

static void __test_random_generate_next() {
    random_generate_next();
}
ANK_FUNCTION(__test_random_generate_next);

static int __test_random_1_3bit() {
    return random_data_struct()->random1_3bit;
}
ANK_FUNCTION(__test_random_1_3bit);

static int __test_random_1_15bit() {
    return random_data_struct()->random1_15bit;
}
ANK_FUNCTION(__test_random_1_15bit);

static void __test_floods_set_quality(int initial, int next) {
    floods().quality_initial = initial;
    floods().quality_next = next;
}
ANK_FUNCTION_2(__test_floods_set_quality);

static int __test_floods_quality_next() {
    return floods().quality_next;
}
ANK_FUNCTION(__test_floods_quality_next);

static void __test_floods_update_next_params() {
    floods().update_next_flood_params();
}
ANK_FUNCTION(__test_floods_update_next_params);

// Queue fid at a ferry landing the way building_ferry::try_enter_ferry does.
static int __test_ferry_landing_enqueue(int bid, int fid) {
    building* b = building_get(bid);
    auto* landing = b ? b->dcast_ferry() : nullptr;
    figure* f = figure_get(fid);
    if (!landing || !f || !f->is_alive() || !landing->queue_push((figure_id)fid)) {
        return 0;
    }
    f->action_state_before_attack = (uint8_t)f->action_state;
    f->action_state = f->dcast()->ferry_wait_action();
    f->route_remove();
    return 1;
}
ANK_FUNCTION_2(__test_ferry_landing_enqueue);

static int __test_ferry_boat_load(int boat_fid, int bid) {
    building* b = building_get(bid);
    if (!test_ferry_boat(boat_fid) || !b || !b->dcast_ferry()) {
        return -1;
    }
    das_vm().script_call("load_ferry_boat", {bvariant(boat_fid), bvariant(bid)});
    return __test_ferry_boat_passenger_count(boat_fid);
}
ANK_FUNCTION_2(__test_ferry_boat_load);

static void __test_ferry_boat_unload(int boat_fid, int bid) {
    building* b = building_get(bid);
    if (test_ferry_boat(boat_fid) && b && b->dcast_ferry()) {
        das_vm().script_call("unload_ferry_boat", {bvariant(boat_fid), bvariant(bid)});
    }
}
ANK_FUNCTION_2(__test_ferry_boat_unload);

static int __test_ferry_boat_board_passenger(int boat_fid, int passenger_fid) {
    figure* boat = test_ferry_boat(boat_fid);
    if (!boat || !__test_ferry_landing_enqueue(boat->home()->id, passenger_fid)) {
        return 0;
    }
    return __test_ferry_boat_load(boat_fid, boat->home()->id) > 0 ? 1 : 0;
}
ANK_FUNCTION_2(__test_ferry_boat_board_passenger);
