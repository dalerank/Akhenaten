#include "game/reference_playthrough.h"

#include "building/building.h"
#include "building/construction/build_planner.h"
#include "building/building_house.h"
#include "city/buildings.h"
#include "city/city_finance.h"
#include "city/city_floods.h"
#include "city/city_kingdome_relations.h"
#include "city/city_labor.h"
#include "city/city_population.h"
#include "city/city_resource.h"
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
#include "game/difficulty.h"
#include "game/game_events.h"
#include "game/simulation_time.h"
#include "grid/grid.h"
#include "grid/routing/routing.h"
#include "grid/terrain.h"
#include "io/gamestate/boilerplate.h"
#include "js/js_game.h"
#include "scenario/scenario.h"

#include <cctype>
#include <cstring>

ANK_CONFIG_STRUCT(reference_row_t, month, name, action, type, x, y, x2, y2, w, h, pop, unemployment, after, value)
ANK_CONFIG_STRUCT(reference_mission_t, seed, month_cap, blocked_days, ticks_per_day, city_stored, yards_stored, plan)

reference_playthrough_t& reference_playthrough() {
    return xvalue<reference_playthrough_t>::ref();
}

bool reference_playthrough_t::find(int mission, reference_mission_t& out) {
    bstring64 section;
    section.printf("reference_mission%d", mission);
    out = {};
    return g_config_arch.r_section(section.c_str(), [&out](archive arch) { arch.r(out); });
}

template <typename... Args>
void reference_playthrough_t::log(pcstr fmt, const Args&... args) const {
    bstring1024 line;
    line.printf("[ref:m%03d] ", _mission);
    bstring1024 text;
    text.printf(fmt, args...);
    line.append(text.c_str());
    logs::info("%s", line.c_str());
}

static bstring64 reference_date() {
    bstring64 date;
    date.printf("y=%d m=%d d=%d", simtime().year, simtime().month, simtime().day);
    return date;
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
        _rows.push_back(row_state{false, false, false, 0, 0});
    }
    _month = 0;
    _calendar_month = simtime().month;
    _ticks = 0;
    _won_month = -1;
    _finished = false;
    _failed = "";

    log("start difficulty=%d funds=%d map=%dx%d", (int)difficulty().get(), city_finance().treasury,
      scenario().map.width, scenario().map.height);
    if (!play_rows()) {
        finish();
    }
}

void reference_playthrough_t::stop() {
    _active = false;
    _finished = false;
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

xstring reference_playthrough_t::place_lots(const reference_row_t& row) {
    build_planner& planner = city_planner();
    const int before = city_building_stats().count_total(row.type);
    planner.update(tile2i(row.x, row.y));
    if (planner.can_be_placed() != CAN_PLACE) {
        return "cannot_place";
    }
    planner.construction_start(tile2i(row.x, row.y));
    planner.construction_update(tile2i(row.x + row.w - 1, row.y + row.h - 1));
    planner.construction_finalize();

    const int placed = city_building_stats().count_total(row.type) - before;
    if (placed != row.w * row.h) {
        bstring64 reason;
        reason.printf("placed %d/%d", placed, row.w * row.h);
        return reason.c_str();
    }
    return "";
}

xstring reference_playthrough_t::place_building(const reference_row_t& row, row_state& state) {
    build_planner& planner = city_planner();
    const tile2i tile(row.x, row.y);
    planner.update(tile);
    const int can = planner.can_be_placed();
    if (can != CAN_PLACE) {
        return can == CAN_NOT_BUT_GREEN ? "blocked" : "cannot_place";
    }
    planner.construction_start(tile);
    planner.construction_update(tile);
    planner.construction_finalize();

    const int bid = planner.last_created_building_id();
    planner.validate_last_created();
    if (!bid || reference_building_type(bid) != row.type) {
        return "not_created";
    }
    state.bid = bid;
    state.check_access = true;
    return "";
}

void reference_playthrough_t::clear_site(const reference_row_t& row) {
    const int size = std::max(1, (int)building_static_params::get(row.type).building_size);
    if (!enter_build_mode(BUILDING_CLEAR_LAND)) {
        return;
    }
    const int funds = city_finance().treasury;
    build_planner& planner = city_planner();
    planner.update(tile2i(row.x, row.y));
    planner.construction_start(tile2i(row.x, row.y));
    planner.construction_update(tile2i(row.x + size - 1, row.y + size - 1));
    planner.construction_finalize();
    exit_build_mode();
    log("cleared %s %s cost=%d", row.name.c_str(), reference_date().c_str(), funds - city_finance().treasury);
}

xstring reference_playthrough_t::run_row(const reference_row_t& row, row_state& state) {
    if (row.action == "set_tax") {
        city_taxes().tax_percentage = row.value;
        return "";
    }

    const e_building_type type = row.action == "road" ? BUILDING_ROAD : row.type;
    if (!enter_build_mode(type)) {
        return "build_mode";
    }
    const int funds = city_finance().treasury;
    xstring err;
    if (row.action == "road") {
        err = place_road(row);
    } else if (row.action == "lots") {
        err = place_lots(row);
    } else {
        err = place_building(row, state);
    }
    exit_build_mode();
    if (err.empty()) {
        log("placed %s %s cost=%d", row.name.c_str(), reference_date().c_str(), funds - city_finance().treasury);
    }
    return err;
}

bool reference_playthrough_t::ready(const reference_row_t& row) const {
    if (_month < row.month) {
        return false;
    }
    if (row.pop && city_population().current < row.pop) {
        return false;
    }
    if (row.unemployment && city_labor().unemployment_percentage < row.unemployment) {
        return false;
    }
    if (row.after && !scenario().building_allowed(row.after)) {
        return false;
    }
    if (row.action == "set_tax" || row.action == "road") {
        return true;
    }
    return scenario().building_allowed(row.type);
}

bool reference_playthrough_t::play_rows() {
    for (size_t i = 0; i < _data.plan.size(); ++i) {
        const reference_row_t& row = _data.plan[i];
        row_state& state = _rows[i];
        if (state.done || !ready(row)) {
            continue;
        }
        if (state.lost) {
            clear_site(row);
            state.lost = false;
        }
        const xstring err = run_row(row, state);
        if (err == "blocked" && ++state.blocked_days <= _data.blocked_days) {
            continue;
        }
        if (!err.empty()) {
            bstring256 reason;
            reason.printf("%s: %s", row.name.c_str(), err.c_str());
            fail(reason.c_str());
            return false;
        }
        state.done = true;
        state.blocked_days = 0;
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
        if (reference_building_type(state.bid) != row.type) {
            log("lost %s %s", row.name.c_str(), reference_date().c_str());
            state.bid = 0;
            state.done = false;
            state.lost = true;
            continue;
        }
        if (state.check_access) {
            state.check_access = false;
            if (!building_get(state.bid)->has_road_access) {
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
      _month + 1, reference_date().c_str(), city_population().current, city_finance().treasury,
      city_finance().this_year_view().income.taxes, city_ratings().culture, city_ratings().prosperity,
      city_ratings().monument, (int)city_kingdome().rating, city_population().total_housing_buildings(),
      city_count_houses_at_least(winning.housing_level.goal), winning.housing_count.goal,
      (int)city_labor().unemployment_percentage, city_sentiment().value, city_sentiment().low_mood_cause,
      city_labor().workers_employed, city_labor().workers_needed, city_labor().workers_available,
      city_count_houses_at_least(HOUSE_MODEST_HOMESTEAD), city_count_houses_at_least(HOUSE_SPACIOUS_HOMESTEAD),
      city_count_houses_at_least(HOUSE_MODEST_APARTMENT), city_finance().this_year.income.gold_delivered);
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
    if (_won_month > 0) {
        log("result won_month=%d %s", _won_month, reference_date().c_str());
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

    if (!check_rows()) {
        finish();
        return;
    }
    if (city_victory().state == e_victory_state_won) {
        _won_month = _month + 1;
        log_month_line();
        finish();
        return;
    }
    if (simtime().month != _calendar_month) {
        log_month_line();
        ++_month;
        _calendar_month = simtime().month;
        if (_month >= _data.month_cap) {
            finish();
            return;
        }
    }
    if (!play_rows()) {
        finish();
    }
}

bool __reference_playthrough_start(int mission) {
    return reference_playthrough().load_and_start(mission);
}
ANK_FUNCTION_1(__reference_playthrough_start)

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

    const int mission = scenario().campaign_scenario_id;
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
