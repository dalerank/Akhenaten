#include "game/reference_playthrough.h"

#include "building/monument_mastaba.h"
#include "building/building.h"
#include "building/construction/build_planner.h"
#include "building/building_ferry.h"
#include "building/building_house.h"
#include "building/building_storage.h"
#include "building/building_storage_yard.h"
#include "city/buildings.h"
#include "city/city_finance.h"
#include "city/city_floods.h"
#include "city/city_kingdome_relations.h"
#include "city/city_labor.h"
#include "city/city_population.h"
#include "city/city_resource.h"
#include "city/city_resource_handle.h"
#include "city/city_sentiment.h"
#include "city/city_taxes.h"
#include "city/city_victory.h"
#include "city/ratings.h"
#include "core/calc.h"
#include "core/console_command.h"
#include "core/direction.h"
#include "core/eventbus.h"
#include "core/frame_hooks.h"
#include "core/log.h"
#include "core/random.h"
#include "core/xvalue.h"
#include "das/das_vm.h"
#include "empire/empire.h"
#include "empire/empire_city.h"
#include "game/difficulty.h"
#include "game/game_events.h"
#include "game/governor_journal.h"
#include "game/simulation_time.h"
#include "grid/building.h"
#include "grid/grid.h"
#include "grid/property.h"
#include "grid/road_access.h"
#include "grid/routing/routing.h"
#include "grid/terrain.h"
#include "io/gamestate/boilerplate.h"
#include "core/script_native.h"
#include "scenario/request.h"
#include "scenario/scenario.h"

#include <algorithm>
#include <cctype>
#include <cstdlib>
#include <cstring>
#include <unordered_map>

ANK_CONFIG_STRUCT(reference_row_t, month, name, action, building, x, y, x2, y2, w, h, pop, unemployment, after, value,
  min_funds, city, resource, amount, yard, reserve, size)
ANK_CONFIG_STRUCT(reference_mission_t, seed, month_cap, blocked_days, ticks_per_day, city_stored, yards_stored, plan,
  governor)

static std::unordered_map<int, xstring> reference_plans;
static das_table_reset reset_reference_plans([] { reference_plans.clear(); });
static das_config_table_of<reference_mission_t> reference_mission_table("reference_mission");

reference_playthrough_t& reference_playthrough() {
    return xvalue<reference_playthrough_t>::ref();
}

void reference_playthrough_t::add_plan(int mission, const xstring& file) {
    if (!reference_plans.try_emplace(mission, file).second) {
        logs::warn("[ref] plan %s is ignored, mission %d already has one", file.c_str(), mission);
    }
}

void reference_playthrough_t::add_row(reference_rows_t& plan, const reference_row_t& row) {
    if (plan.full()) {
        logs::warn("[ref] plan row %s is ignored, a plan has at most %d rows", row.name.c_str(), (int)plan.size());
        return;
    }
    plan.push_back(row);
}

bool reference_playthrough_t::find(int mission, reference_mission_t& out) {
    out = {};
    const auto plan = reference_plans.find(mission);
    return plan != reference_plans.end()
           && reference_mission_table.load_file(plan->second.c_str(), reference_mission_table.name, out);
}

void reference_playthrough_t::log_text(pcstr text) const {
    bstring1024 line;
    line.printf("[ref:m%03d] ", _mission);
    line.append(text);
    logs::info("%s", line.c_str());
}

template <typename... Args>
void reference_playthrough_t::log(pcstr fmt, const Args&... args) const {
    bstring1024 text;
    text.printf(fmt, args...);
    log_text(text.c_str());
}

bstring64 reference_playthrough_t::date() const {
    bstring64 text;
    text.printf("y=%d m=%d d=%d", simtime().year, simtime().month, simtime().day);
    return text;
}

static int reference_building_type(int bid) {
    building* b = building_get(bid);
    return (b && b->is_valid()) ? (int)b->type : 0;
}

bool reference_playthrough_t::load_and_start(int mission) {
    stop();
    if (!find(mission, _data)) {
        return false;
    }
    anti_scum_srand((uint32_t)_data.seed);
    if (!GamestateIO::load_mission(mission, true)) {
        return false;
    }
    random_TEMP_SET_DEBUG((uint32_t)_data.seed, (uint32_t)_data.seed);
    events::process();
    start(mission);
    return true;
}

void reference_playthrough_t::start(int mission) {
    if (!_subscribed) {
        _subscribed = true;
        frame_events().on_sim_tick.add([this] { after_tick(); });
    }
    _mission = mission;
    _active = true;
    _rows.clear();
    for (size_t i = 0; i < _data.plan.size(); ++i) {
        _rows.push_back(row_state{false, false, false, 0, 0, false, false});
    }
    _month = 0;
    _calendar_month = simtime().month;
    _ticks = 0;
    _won_month = -1;
    _finished = false;
    _failed = "";
    _gift_row = -1;
    _governor.start(_data.governor);
    governor_journal().open_reference(mission, _data.seed);

    log("start difficulty=%d funds=%d map=%dx%d", (int)difficulty().get(), city_finance().treasury(),
      scenario().map.width, scenario().map.height);
    if (!play_rows()) {
        finish();
    }
}

void reference_playthrough_t::stop() {
    _active = false;
    _finished = false;
    _governor.stop();
    governor_journal().close(governor_journal_t::e_owner_reference);
}

bool reference_playthrough_t::enter_build_mode(e_building_type type) {
    events::emit(event_city_building_mode{type});
    events::process();
    return city_planner().build_type == type;
}

void reference_playthrough_t::exit_build_mode() {
    if (city_planner().in_progress) {
        city_planner().construction_cancel();
    }
    events::emit(event_city_building_mode{BUILDING_NONE});
    events::process();
}

bool reference_playthrough_t::route_tiles(tile2i start, tile2i end, svector<tile2i, 400>& tiles) const {
    static const int direction_indices[8][4] = {
      {0, 2, 6, 4},
      {0, 2, 6, 4},
      {2, 4, 0, 6},
      {2, 4, 0, 6},
      {4, 6, 2, 0},
      {4, 6, 2, 0},
      {6, 0, 4, 2},
      {6, 0, 4, 2},
    };

    int grid_offset = end.grid_offset();
    for (int guard = 1; guard < 400; ++guard) {
        const int distance = routing().distance(grid_offset);
        if (distance <= 0) {
            return false;
        }

        const tile2i tile(grid_offset);
        tiles.push_back(tile);

        const int direction = calc_general_direction(tile, start);
        if (direction == DIR_8_NONE) {
            return true;
        }

        bool routed = false;
        for (int index : direction_indices[direction]) {
            const int next_offset = grid_offset + map_grid_direction_delta(index);
            const int next_distance = routing().distance(next_offset);
            if (next_distance > 0 && next_distance < distance) {
                grid_offset = next_offset;
                routed = true;
                break;
            }
        }

        if (!routed) {
            return false;
        }
    }
    return false;
}

xstring reference_playthrough_t::place_road(const reference_row_t& row) {
    const tile2i start(row.x, row.y);
    const tile2i end(row.x2, row.y2);
    if (!routing().calculate_distances_for_building(ROUTED_BUILDING_ROAD, start)) {
        return "no_routing";
    }

    svector<tile2i, 400> tiles;
    if (!route_tiles(start, end, tiles)) {
        return "no_path";
    }

    build_planner& planner = city_planner();
    planner.update(end);
    planner.construction_start(start);
    planner.construction_update(end);
    planner.construction_finalize();
    for (const tile2i& tile : tiles) {
        if (!map_terrain_is(tile, TERRAIN_ROAD)) {
            bstring64 reason;
            reason.printf("not_road:%d,%d", tile.x(), tile.y());
            return reason.c_str();
        }
    }
    return "";
}

xstring reference_playthrough_t::placement_error(int can) {
    if (can == CAN_NOT_BUT_GREEN) {
        return "blocked";
    }
    const xstring warning = city_planner().warning();
    if (warning == "#too_close_to_enemy_troops") {
        return "enemy_near";
    }
    if (warning == "#no_taxes_without_palace") {
        return "no_palace";
    }
    if (warning == "#must_build_on_cleared_land") {
        return "blocked";
    }
    if (warning.empty()) {
        return "cannot_place";
    }
    bstring64 reason;
    reason.printf("cannot_place %s", warning.c_str());
    return reason.c_str();
}

xstring reference_playthrough_t::place_lots(const reference_row_t& row) {
    build_planner& planner = city_planner();
    const int before = city_building_stats().count_total(row.building);
    planner.update(tile2i(row.x, row.y));
    const int can = planner.can_be_placed();
    if (can != CAN_PLACE) {
        return placement_error(can);
    }
    planner.construction_start(tile2i(row.x, row.y));
    planner.construction_update(tile2i(row.x + row.w - 1, row.y + row.h - 1));
    planner.construction_finalize();

    const int placed = city_building_stats().count_total(row.building) - before;
    if (placed != row.w * row.h) {
        bstring64 reason;
        reason.printf("placed %d/%d", placed, row.w * row.h);
        return reason.c_str();
    }
    return "";
}

int reference_playthrough_t::decor_tiles(const reference_row_t& row) const {
    int count = 0;
    for (int y = row.y; y < row.y + row.h; ++y) {
        for (int x = row.x; x < row.x + row.w; ++x) {
            const tile2i tile(x, y);
            const bool decor = row.building == BUILDING_PLAZA ? map_property_is_plaza_or_earthquake(tile)
                                                              : map_terrain_is(tile, TERRAIN_GARDEN);
            count += decor ? 1 : 0;
        }
    }
    return count;
}

xstring reference_playthrough_t::place_decor(const reference_row_t& row) {
    if (row.building != BUILDING_PLAZA && row.building != BUILDING_GARDENS) {
        return "decor_type";
    }
    const int before = decor_tiles(row);
    build_planner& planner = city_planner();
    planner.update(tile2i(row.x, row.y));
    const int can = planner.can_be_placed();
    if (can != CAN_PLACE) {
        return placement_error(can);
    }
    planner.construction_start(tile2i(row.x, row.y));
    planner.construction_update(tile2i(row.x + row.w - 1, row.y + row.h - 1));
    planner.construction_finalize();

    const int placed = decor_tiles(row) - before;
    if (placed <= 0) {
        return "decor_none";
    }
    return "";
}

xstring reference_playthrough_t::place_building(const reference_row_t& row, row_state& state) {
    build_planner& planner = city_planner();
    const tile2i tile(row.x, row.y);
    planner.update(tile);
    const int can = planner.can_be_placed();
    if (can != CAN_PLACE) {
        return placement_error(can);
    }
    planner.construction_start(tile);
    planner.construction_update(tile);
    planner.construction_finalize();

    const int bid = planner.last_created_building_id();
    planner.validate_last_created();
    if (!bid || reference_building_type(bid) != row.building) {
        return "not_created";
    }
    state.bid = bid;
    state.check_access = true;
    if (row.building == BUILDING_FERRY && (row.x2 || row.y2)) {
        return place_partner_landing(row, bid);
    }
    return "";
}

xstring reference_playthrough_t::place_partner_landing(const reference_row_t& row, int first) {
    build_planner& planner = city_planner();
    const tile2i tile(row.x2, row.y2);
    planner.update(tile);
    const int can = planner.can_be_placed();
    if (can != CAN_PLACE) {
        return placement_error(can);
    }
    planner.construction_start(tile);
    planner.construction_update(tile);
    planner.construction_finalize();
    const int bid = planner.last_created_building_id();
    planner.validate_last_created();
    if (!bid || reference_building_type(bid) != row.building) {
        return "partner_not_created";
    }
    building_ferry::update_routes();
    building_ferry* ferry = building_get(first)->dcast_ferry();
    if (!ferry || !ferry->partner() || ferry->partner()->id != bid) {
        return "partner_not_linked";
    }
    return "";
}

xstring reference_playthrough_t::open_trade(const reference_row_t& row) {
    empire_city* city = empire().city(row.city);
    if (!city || !city->in_use || !city->can_trade()) {
        return "cannot_trade";
    }
    if (!city->is_open) {
        city->is_open = true;
        empire().ref_full_object(city->empire_object_id)->trade_route_open = 1;
        events::emit(event_finance_request{efinance_request_construction, city->cost_to_open});
    }
    return "";
}

xstring reference_playthrough_t::set_trade(const reference_row_t& row) {
    const bool import = row.action == "import";
    const e_trade_status want = import ? TRADE_STATUS_IMPORT : TRADE_STATUS_EXPORT;
    city_resource_handle resource{row.resource};
    for (int click = 0; click < 3 && resource.trade_status() != want; ++click) {
        if (import) {
            resource.cycle_trade_import();
        } else {
            resource.cycle_trade_export();
        }
    }
    if (resource.trade_status() != want) {
        return "trade_status";
    }
    resource.change_trading_amount(row.amount - resource.trading_amount());
    return "";
}

xstring reference_playthrough_t::set_wages(const reference_row_t& row) {
    events::emit(event_finance_change_wages{row.value - city_finance().wages});
    return "";
}

xstring reference_playthrough_t::set_salary(const reference_row_t& row) {
    if (row.value < 0 || row.value > PLAYER_RANK_PHARAOH) {
        return "salary_rank";
    }
    events::emit(event_player_set_salary{row.value});
    return "";
}

int reference_playthrough_t::row_index(xstring name) const {
    for (size_t i = 0; i < _data.plan.size(); ++i) {
        if (_data.plan[i].name == name) {
            return (int)i;
        }
    }
    return -1;
}

int reference_playthrough_t::request_index(e_resource resource) const {
    const auto requests = scenario_requests().visible();
    for (int i = 0; i < (int)requests.size(); ++i) {
        if (requests[i].resource == resource && scenario_requests().can_comply(requests[i])) {
            return i;
        }
    }
    return -1;
}

xstring reference_playthrough_t::dispatch(const reference_row_t& row) {
    const int index = request_index(row.resource);
    if (index < 0) {
        return "no_request";
    }
    scenario_requests().dispatch(index);
    return "";
}

xstring reference_playthrough_t::gift(const reference_row_t& row) {
    if (row.size < 0 || row.size > 2) {
        return "gift_size";
    }
    _gift_row = row_index(row.name);
    _gift_savings = city_kingdome().personal_savings;
    events::emit(event_send_gift_to_kingdome{row.size});
    return "";
}

void reference_playthrough_t::check_gift() {
    if (_gift_row < 0) {
        return;
    }
    const reference_row_t& row = _data.plan[_gift_row];
    const int savings = city_kingdome().personal_savings;
    if (savings < _gift_savings) {
        log("placed %s %s cost=%d", row.name.c_str(), date().c_str(), _gift_savings - savings);
    } else {
        log("skipped %s %s savings=%d", row.name.c_str(), date().c_str(), savings);
    }
    _gift_row = -1;
}

int reference_playthrough_t::offered_gift() const {
    auto& events = scenario().events;
    for (int id = 0; id < events.events_count(); ++id) {
        const event_ph_t* e = events.at(id);
        if (!e || !e->is_active || e->type != EVENT_TYPE_GIFT_FROM_PHARAOH) {
            continue;
        }
        const e_gift_state state = (e_gift_state)e->event_state;
        if (state == GIFT_STATE_OFFERED || state == GIFT_STATE_OFFERED_AGAIN || state == GIFT_STATE_OFFERED_LAST) {
            return id;
        }
    }
    return -1;
}

xstring reference_playthrough_t::accept_gift() {
    const int id = offered_gift();
    if (id < 0) {
        return "no_gift";
    }
    return scenario().events.gift_reply(id, GIFT_BUTTON_ACCEPT) ? "" : "gift_refused";
}

bool reference_playthrough_t::accept_only(int bid, e_resource resource) {
    building_storage* storage = building_get(bid)->dcast_storage();
    if (!storage) {
        return false;
    }
    const int storage_id = storage->storage_id();
    building_storage_accept_none(storage_id);
    for (int click = 0; click < 4 && building_storage_get(storage_id)->resource_state[resource] != STORAGE_STATE_ACCEPT;
      ++click) {
        building_storage_cycle_resource_state(storage_id, resource, false);
    }
    return building_storage_get(storage_id)->resource_state[resource] == STORAGE_STATE_ACCEPT;
}

xstring reference_playthrough_t::storage_accept(const reference_row_t& row) {
    const int index = row_index(row.yard);
    building_storage* storage = index >= 0 ? building_get(_rows[index].bid)->dcast_storage() : nullptr;
    if (!storage) {
        return "no_storage";
    }
    const int storage_id = storage->storage_id();
    const e_storage_state wanted = row.action == "storage_get" ? STORAGE_STATE_GET : STORAGE_STATE_ACCEPT;
    if (row.action == "yard_only") {
        building_storage_accept_none(storage_id);
    }
    for (int click = 0; click < 4 && building_storage_get(storage_id)->resource_state[row.resource] != wanted;
      ++click) {
        building_storage_cycle_resource_state(storage_id, row.resource, false);
    }
    return building_storage_get(storage_id)->resource_state[row.resource] == wanted ? "" : "storage_state";
}

bool reference_playthrough_t::sets_storage(const reference_row_t& row) {
    return row.action == "yard_only" || row.action == "yard_accept" || row.action == "storage_get";
}

bool reference_playthrough_t::planned_at(tile2i tile) const {
    for (size_t i = 0; i < _data.plan.size(); ++i) {
        if (_rows[i].done || !row_builds(_data.plan[i])) {
            continue;
        }
        tile2i from;
        tile2i to;
        site_area(_data.plan[i], from, to);
        if (tile.x() >= from.x() && tile.x() <= to.x() && tile.y() >= from.y() && tile.y() <= to.y()) {
            return true;
        }
    }
    return false;
}

bool reference_playthrough_t::reaches_road(e_building_type type, tile2i tile, int size) const {
    if (type == BUILDING_HOUSE_VACANT_LOT) {
        return map_closest_road_within_radius(tile, size, governor_site_t::HOUSE_ROAD_DISTANCE).valid();
    }
    return building_static_params::get(type).flags.no_road_access || map_has_road_access(tile, size);
}

int reference_playthrough_t::place_at(e_building_type type, tile2i tile) {
    if (_governor.refuses_hire(type)) {
        return 0;
    }
    build_planner& planner = city_planner();
    planner.update(tile);
    if (planner.can_be_placed() != CAN_PLACE) {
        return 0;
    }
    planner.construction_start(tile);
    planner.construction_update(tile);
    planner.construction_finalize();
    const bool lot = type == BUILDING_HOUSE_VACANT_LOT;
    const int bid = lot ? map_building_at(tile) : planner.last_created_building_id();
    planner.validate_last_created();
    return bid && reference_building_type(bid) == type ? bid : 0;
}

int reference_playthrough_t::place_building_at(e_building_type type, tile2i tile) {
    if (!enter_build_mode(type)) {
        return 0;
    }
    const int bid = place_at(type, tile);
    exit_build_mode();
    _built_today |= bid > 0;
    governor_journal().placed(type, tile, bid > 0);
    return bid;
}

bool reference_playthrough_t::lay_road(const std::vector<tile2i>& tiles) {
    if (tiles.empty() || !enter_build_mode(BUILDING_ROAD)) {
        return false;
    }
    build_planner& planner = city_planner();
    bool laid = true;
    for (const tile2i& tile : tiles) {
        if (map_terrain_is(tile, TERRAIN_ROAD)) {
            continue;
        }
        planner.update(tile);
        planner.construction_start(tile);
        planner.construction_update(tile);
        planner.construction_finalize();
        laid &= map_terrain_is(tile, TERRAIN_ROAD);
    }
    exit_build_mode();
    governor_journal().placed(BUILDING_ROAD, tiles.front(), laid);
    _built_today = true;
    return laid;
}

void reference_playthrough_t::clear_tile(tile2i tile, int size) {
    if (!enter_build_mode(BUILDING_CLEAR_LAND)) {
        return;
    }
    build_planner& planner = city_planner();
    planner.update(tile);
    planner.construction_start(tile);
    planner.construction_update(tile2i(tile.x() + size - 1, tile.y() + size - 1));
    planner.construction_finalize();
    exit_build_mode();
}

int reference_playthrough_t::place_near(e_building_type type, tile2i center, int radius, xstring zone,
  bool spare_plan) {
    if (_governor.refuses_hire(type)) {
        governor_journal().refused_search(type, center, radius, true);
        return 0;
    }
    if (!enter_build_mode(type)) {
        governor_journal().refused_search(type, center, radius, false);
        return 0;
    }
    journal_search_t search{type, center, radius};
    const int size = std::max(1, (int)building_static_params::get(type).building_size);
    int placed = 0;
    for (int ring = 0; ring <= radius && !placed; ++ring) {
        for (int dy = -ring; dy <= ring && !placed; ++dy) {
            for (int dx = -ring; dx <= ring && !placed; ++dx) {
                if (std::max(std::abs(dx), std::abs(dy)) != ring) {
                    continue;
                }
                const tile2i tile(center.x() + dx, center.y() + dy);
                if (!map_grid_is_inside(tile, vec2i{size, size})) {
                    ++search.off_map;
                    continue;
                }
                if (!reaches_road(type, tile, size)) {
                    ++search.no_road;
                    continue;
                }
                if (!zone.empty() && !_governor.in_zone(zone, tile, size)) {
                    ++search.outside_zone;
                    continue;
                }
                bool planned = false;
                for (int i = 0; i < size * size && !planned; ++i) {
                    const tile2i part(tile.x() + i % size, tile.y() + i / size);
                    planned = (spare_plan && planned_at(part)) || _governor.keeps_free(type, part);
                }
                if (planned || _governor.cuts_off(tile, size)) {
                    ++search.kept_free;
                    continue;
                }
                ++search.tried;
                placed = place_at(type, tile);
                search.placed = placed ? tile : tile2i::invalid;
            }
        }
    }
    exit_build_mode();
    governor_journal().searched(search);
    _built_today |= placed > 0;
    return placed;
}

void reference_playthrough_t::pause_imports(bool pause) {
    for (size_t i = 0; i < _data.plan.size(); ++i) {
        const reference_row_t& row = _data.plan[i];
        if (row.action != "import" || !_rows[i].done || (pause && !_governor.holds_import(row.resource))) {
            continue;
        }
        city_resource_handle resource{row.resource};
        if (!pause) {
            set_trade(row);
            continue;
        }
        for (int click = 0; click < 3 && resource.trade_status() != TRADE_STATUS_NONE; ++click) {
            resource.cycle_trade_import();
        }
    }
}

xstring reference_playthrough_t::release_reserve(xstring kind) {
    for (size_t i = 0; i < _data.plan.size(); ++i) {
        row_state& state = _rows[i];
        if (_data.plan[i].reserve == kind && !state.released && !state.done) {
            state.released = true;
            return _data.plan[i].name;
        }
    }
    return "";
}

void reference_playthrough_t::clear_site(const reference_row_t& row) {
    if (!enter_build_mode(BUILDING_CLEAR_LAND)) {
        return;
    }
    tile2i from;
    tile2i to;
    site_area(row, from, to);
    const int funds = city_finance().treasury();
    build_planner& planner = city_planner();
    planner.update(from);
    planner.construction_start(from);
    planner.construction_update(to);
    planner.construction_finalize();
    exit_build_mode();
    log("cleared %s %s cost=%d", row.name.c_str(), date().c_str(), funds - city_finance().treasury());
}

void reference_playthrough_t::restore_roads(const reference_row_t& lost) {
    tile2i from;
    tile2i to;
    site_area(lost, from, to);
    for (size_t i = 0; i < _data.plan.size(); ++i) {
        const reference_row_t& road = _data.plan[i];
        if (road.action != "road" || !_rows[i].done) {
            continue;
        }
        tile2i road_from;
        tile2i road_to;
        site_area(road, road_from, road_to);
        bool missing = false;
        for (int y = std::max(from.y(), road_from.y()); y <= std::min(to.y(), road_to.y()); ++y) {
            for (int x = std::max(from.x(), road_from.x()); x <= std::min(to.x(), road_to.x()); ++x) {
                missing |= !map_terrain_is(tile2i(x, y), TERRAIN_ROAD);
            }
        }
        if (!missing || !enter_build_mode(BUILDING_ROAD)) {
            continue;
        }
        const int funds = city_finance().treasury();
        const xstring err = place_road(road);
        exit_build_mode();
        if (err.empty()) {
            log("restored %s for %s %s cost=%d", road.name.c_str(), lost.name.c_str(), date().c_str(),
              funds - city_finance().treasury());
        }
    }
}

xstring reference_playthrough_t::run_row(const reference_row_t& row, row_state& state) {
    if (row.action == "set_tax") {
        events::emit(event_finance_change_tax{row.value - city_taxes().tax_percentage});
        return "";
    }
    if (row.action == "gift") {
        return gift(row);
    }
    if (row.action == "clear") {
        clear_site(row);
        return "";
    }

    if (!row_builds(row)) {
        const int funds = city_finance().treasury();
        xstring err;
        if (row.action == "set_wages") {
            err = set_wages(row);
        } else if (row.action == "set_salary") {
            err = set_salary(row);
        } else if (row.action == "open_trade") {
            err = open_trade(row);
        } else if (row.action == "import" || row.action == "export") {
            err = set_trade(row);
        } else if (sets_storage(row)) {
            err = storage_accept(row);
        } else if (row.action == "dispatch") {
            err = dispatch(row);
        } else if (row.action == "accept_gift") {
            err = accept_gift();
        } else {
            err = "unknown_action";
        }
        if (err.empty()) {
            log("placed %s %s cost=%d", row.name.c_str(), date().c_str(), funds - city_finance().treasury());
        }
        return err;
    }

    const e_building_type type = row.action == "road" ? BUILDING_ROAD : row.building;
    if (!enter_build_mode(type)) {
        return "build_mode";
    }
    const int funds = city_finance().treasury();
    xstring err;
    if (row.action == "road") {
        err = place_road(row);
    } else if (row.action == "lots") {
        err = place_lots(row);
    } else if (row.action == "decor") {
        err = place_decor(row);
    } else {
        err = place_building(row, state);
    }
    exit_build_mode();
    if (err.empty()) {
        log("placed %s %s cost=%d", row.name.c_str(), date().c_str(), funds - city_finance().treasury());
    }
    return err;
}

bool reference_playthrough_t::ready(const reference_row_t& row, const row_state& state) const {
    if (!row.reserve.empty() && !state.released) {
        return false;
    }
    if (_month < row.month || (!state.released && !triggered(row))) {
        return false;
    }
    if (row.after && !scenario().building_allowed(row.after)) {
        return false;
    }
    int min_funds = row.min_funds;
    if (state.lost && row_builds(row)) {
        min_funds = std::min(min_funds, (int)building_static_params::get(row.building).get_cost());
    }
    if (min_funds && city_finance().treasury() < min_funds) {
        return false;
    }
    if (row.action == "import") {
        return !_governor.holds_import(row.resource) && city_resource_handle{row.resource}.can_import(true);
    }
    if (row.action == "export") {
        return city_resource_handle{row.resource}.can_export(true);
    }
    if (row.action == "dispatch") {
        return request_index(row.resource) >= 0;
    }
    if (row.action == "accept_gift") {
        return offered_gift() >= 0;
    }
    if (sets_storage(row)) {
        const int index = row_index(row.yard);
        return index >= 0 && _rows[index].bid;
    }
    if (row.action == "road" || !row_builds(row)) {
        return true;
    }
    return scenario().building_allowed(row.building);
}

bool reference_playthrough_t::triggered(const reference_row_t& row) const {
    if (row.pop && city_population().current < row.pop) {
        return false;
    }
    return !row.unemployment || city_labor().unemployment_percentage >= row.unemployment;
}

bool reference_playthrough_t::row_builds(const reference_row_t& row) const {
    return row.action == "road" || row.action == "lots" || row.action == "decor" || row.action == "build";
}

vec2i reference_playthrough_t::site_size(e_building_type type) const {
    if (building_type_any_of(type, {BUILDING_SMALL_MASTABA, BUILDING_MEDIUM_MASTABA, BUILDING_LARGE_MASTABA})) {
        const vec2i tiles = building_mastaba::get_params(type).init_tiles;
        return vec2i{tiles.y, tiles.x};
    }
    const int size = std::max(1, (int)building_static_params::get(type).building_size);
    return vec2i{size, size};
}

vec2i reference_playthrough_t::site_door(e_building_type type) const {
    if (building_type_any_of(type, {BUILDING_SMALL_MASTABA, BUILDING_MEDIUM_MASTABA, BUILDING_LARGE_MASTABA})) {
        return vec2i{0, building_mastaba::get_params(type).init_tiles.x};
    }
    return vec2i{0, 0};
}

void reference_playthrough_t::site_area(const reference_row_t& row, tile2i& from, tile2i& to) const {
    int x0 = row.x;
    int y0 = row.y;
    int x1 = row.x;
    int y1 = row.y;
    if (row.action == "road") {
        x0 = std::min(row.x, row.x2);
        y0 = std::min(row.y, row.y2);
        x1 = std::max(row.x, row.x2);
        y1 = std::max(row.y, row.y2);
    } else if (row.action == "lots" || row.action == "decor" || row.action == "clear") {
        x1 = row.x + std::max(1, row.w) - 1;
        y1 = row.y + std::max(1, row.h) - 1;
    } else {
        const vec2i size = site_size(row.building);
        x1 = row.x + size.x - 1;
        y1 = row.y + size.y - 1;
    }
    from = tile2i(x0, y0);
    to = tile2i(x1, y1);
}

template <typename Test>
bool reference_playthrough_t::site_any(const reference_row_t& row, Test test) const {
    if (!row_builds(row)) {
        return false;
    }
    tile2i from;
    tile2i to;
    site_area(row, from, to);
    for (int y = from.y(); y <= to.y(); ++y) {
        for (int x = from.x(); x <= to.x(); ++x) {
            if (test(tile2i(x, y))) {
                return true;
            }
        }
    }
    return false;
}

bool reference_playthrough_t::site_flooded(const reference_row_t& row) const {
    return site_any(row,
      [](tile2i tile) { return map_terrain_is(tile, TERRAIN_FLOODPLAIN) && map_terrain_is(tile, TERRAIN_WATER); });
}

bool reference_playthrough_t::site_ruined(const reference_row_t& row) const {
    return site_any(row, [](tile2i tile) { return map_terrain_is(tile, TERRAIN_BUILDING | TERRAIN_RUBBLE); });
}

bool reference_playthrough_t::play_rows() {
    for (size_t i = 0; i < _data.plan.size(); ++i) {
        const reference_row_t& row = _data.plan[i];
        row_state& state = _rows[i];
        if (state.done || !ready(row, state)) {
            continue;
        }
        governor_journal_t::scope_t scope(e_journal_rule_plan, row.building,
          {{"row", row.name.c_str()}, {"action", row.action.c_str()}, {"x", row.x}, {"y", row.y}});
        if (state.lost) {
            if (site_ruined(row)) {
                clear_site(row);
            }
            restore_roads(row);
            state.lost = _governor.reclears_ruins();
        }
        xstring err = run_row(row, state);
        if (!err.empty() && err != "enemy_near" && err != "no_palace" && site_flooded(row)) {
            err = "flooded";
        }
        if (err == "enemy_near" || err == "flooded" || err == "no_palace") {
            governor_journal().outcome(e_journal_outcome_waiting, err.c_str());
            if (!state.wait_logged) {
                state.wait_logged = true;
                log("waiting %s %s %s", row.name.c_str(), date().c_str(), err.c_str());
            }
            continue;
        }
        if (err == "blocked" && ++state.blocked_days <= _data.blocked_days) {
            governor_journal().outcome(e_journal_outcome_blocked, err.c_str());
            continue;
        }
        if (!err.empty()) {
            bstring256 reason;
            governor_journal().outcome(e_journal_outcome_failed, err.c_str());
            reason.printf("%s: %s", row.name.c_str(), err.c_str());
            fail(reason.c_str());
            return false;
        }
        governor_journal().outcome(e_journal_outcome_done);
        state.done = true;
        state.lost = false;
        state.wait_logged = false;
        state.blocked_days = 0;
        return true;
    }
    return true;
}

bool reference_playthrough_t::check_rows() {
    for (size_t i = 0; i < _data.plan.size(); ++i) {
        const reference_row_t& row = _data.plan[i];
        row_state& state = _rows[i];
        if (!state.bid) {
            continue;
        }
        if (reference_building_type(state.bid) != row.building) {
            log("lost %s %s", row.name.c_str(), date().c_str());
            state.bid = 0;
            state.done = false;
            state.lost = true;
            for (size_t j = 0; j < _data.plan.size(); ++j) {
                if (_data.plan[j].yard == row.name) {
                    _rows[j].done = false;
                }
            }
            continue;
        }
        if (state.check_access) {
            state.check_access = false;
            building* b = building_get(state.bid);
            if (b->params().laborers > 0 && !b->has_road_access) {
                bstring256 reason;
                reason.printf("%s: no road access", row.name.c_str());
                fail(reason.c_str());
                return false;
            }
        }
    }
    return true;
}

static bstring32 reference_resource_name(e_resource resource) {
    bstring32 name;
    pcstr token = e_resource_tokens.name(resource);
    if (!token) {
        name.printf("%d", (int)resource);
        return name;
    }
    if (!strncmp(token, "RESOURCE_", 9)) {
        token += 9;
    }
    for (; *token; ++token) {
        const char c[2] = {(char)::tolower((unsigned char)*token), 0};
        name.append(c);
    }
    return name;
}

void reference_playthrough_t::log_month_line() {
    const auto& winning = scenario().win_criteria;
    bstring1024 line;
    line.printf("month=%d %s pop=%d funds=%d taxes=%d culture=%d prosperity=%d monument=%d kingdom=%d houses=%d "
                "housing_goal=%d/%d unemployment=%d mood=%d/%d workers=%d/%d/%d levels=%d/%d/%d gold=%d",
      _month + 1, date().c_str(), city_population().current, city_finance().treasury(),
      city_finance().this_year_view().income.taxes, city_ratings().culture, city_ratings().prosperity,
      city_ratings().monument, (int)city_kingdome().rating, city_population().total_housing_buildings(),
      city_population().houses_at_least(winning.housing_level.goal), winning.housing_count.goal,
      (int)city_labor().unemployment_percentage, city_sentiment().value, city_sentiment().low_mood_cause,
      city_labor().workers_employed, city_labor().workers_needed, city_labor().workers_available,
      city_population().houses_at_least(HOUSE_MODEST_HOMESTEAD),
      city_population().houses_at_least(HOUSE_SPACIOUS_HOMESTEAD),
      city_population().houses_at_least(HOUSE_MODEST_APARTMENT), city_finance().this_year.income.gold_delivered);
    for (e_resource resource : _data.city_stored) {
        bstring64 field;
        field.printf(" %s=%d", reference_resource_name(resource).c_str(), city_resource().stored(resource));
        line.append(field.c_str());
    }
    for (e_resource resource : _data.yards_stored) {
        bstring64 field;
        field.printf(" %s=%d", reference_resource_name(resource).c_str(), city_resource().yards_stored(resource));
        line.append(field.c_str());
    }
    bstring64 tail;
    tail.printf(" flood=%d win=%d", (int)floods().state, (int)city_victory().state);
    line.append(tail.c_str());
    log("%s", line.c_str());
}

void reference_playthrough_t::fail(xstring reason) {
    _failed = reason;
    log("FAIL %s", reason.c_str());
}

void reference_playthrough_t::finish() {
    _finished = true;
    governor_journal().result(_won_month, _failed.c_str());
    governor_journal().close(governor_journal_t::e_owner_reference);
    if (_won_month > 0) {
        log("result won_month=%d %s", _won_month, date().c_str());
    } else if (!_failed.empty()) {
        log("result not_won failed=%s", _failed.c_str());
    } else {
        log("result not_won");
    }
}

void reference_playthrough_t::after_tick() {
    if (!_active || _finished) {
        return;
    }
    if (scenario().campaign_scenario_id != _mission) {
        stop();
        return;
    }
    if (++_ticks < _data.ticks_per_day) {
        return;
    }
    _ticks = 0;

    check_gift();
    if (!check_rows()) {
        finish();
        return;
    }
    if (city_victory().state == e_victory_state_won) {
        _won_month = _month + 1;
        log_month_line();
        governor_journal().month();
        finish();
        return;
    }
    if (simtime().month != _calendar_month) {
        log_month_line();
        governor_journal().month();
        _governor.monthly(*this);
        ++_month;
        _calendar_month = simtime().month;
        if (_month >= _data.month_cap) {
            finish();
            return;
        }
    }
    _built_today = false;
    _governor.daily(*this);
    if (_built_today && _governor.one_building_per_day()) {
        return;
    }
    if (!play_rows()) {
        finish();
    }
}

bool __reference_playthrough_start(int mission) {
    return reference_playthrough().load_and_start(mission);
}
ANK_FUNCTION(__reference_playthrough_start)

bool __reference_playthrough_running() {
    const reference_playthrough_t& ref = reference_playthrough();
    return ref.active() && !ref.finished();
}
ANK_FUNCTION(__reference_playthrough_running)

int __reference_playthrough_won_month() {
    return reference_playthrough().won_month();
}
ANK_FUNCTION(__reference_playthrough_won_month)

declare_console_command_p(reference_run) {
    const bstring128 arg = args.next_str();
    reference_playthrough_t& ref = reference_playthrough();
    if (arg == "stop") {
        ref.stop();
        out.println("reference playthrough stopped");
        return;
    }

    const bool numeric = !arg.empty() && std::all_of(arg.c_str(), arg.c_str() + arg.len(), [](char c) {
        return ::isdigit((unsigned char)c) != 0;
    });
    if (!arg.empty() && !numeric) {
        out.printf("usage: reference_run [mission number | stop]\n");
        return;
    }
    const int mission = numeric ? ::atoi(arg.c_str()) : scenario().campaign_scenario_id;
    reference_mission_t data;
    if (!reference_playthrough_t::find(mission, data)) {
        out.printf("no reference playthrough for mission %d\n", mission);
        return;
    }
    if (!ref.load_and_start(mission)) {
        out.printf("mission %d failed to load\n", mission);
        return;
    }
    out.printf("reference playthrough for mission %d started\n", mission);
}
