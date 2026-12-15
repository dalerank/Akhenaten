#include "game/governor_care.h"

#include "building/building.h"
#include "building/building_house.h"
#include "building/construction/build_planner.h"
#include "city/buildings.h"
#include "city/city_festival.h"
#include "city/city_finance.h"
#include "city/city_resource.h"
#include "city/city_resource_handle.h"
#include "city/city_labor.h"
#include "city/city_religion.h"
#include "city/city_sentiment.h"
#include "city/city_taxes.h"
#include "core/calc.h"
#include "game/game_events.h"
#include "grid/grid.h"
#include "grid/orientation.h"
#include "grid/terrain.h"
#include "scenario/request.h"
#include "scenario/scenario.h"

#include <algorithm>

static constexpr int FESTIVAL_SQUARE_SIZE = 5;
static constexpr int FESTIVAL_SQUARE_MIDDLE = 2;

bool governor_care_t::square_road(int dx, int dy) {
    return dx == FESTIVAL_SQUARE_MIDDLE || dy == FESTIVAL_SQUARE_MIDDLE;
}

void governor_care_t::place(tile2i tile) {
    build_planner& planner = city_planner();
    planner.construction_start(tile);
    planner.construction_update(tile);
    planner.construction_finalize();
}

bool governor_care_t::build_mode(e_building_type type) {
    events::emit(event_city_building_mode{type});
    events::process();
    return city_planner().build_type == type;
}

bool governor_care_t::short_of_people() {
    return city_labor().workers_needed > 0 && empty_houses() > 0;
}

int governor_care_t::empty_houses() {
    int count = 0;
    buildings_house_do(
      [&](building_house* house) { count += house->base.is_main() && house->house_population() <= 0; });
    return count;
}

bool governor_care_t::unhappy() const {
    const int limit = short_of_people() ? _rules.mood_high : _rules.mood_low;
    return city_sentiment().value < limit;
}

bool governor_care_t::can_press() const {
    return city_sentiment().value >= _rules.mood_high;
}

int governor_care_t::tax_relief() const {
    if (!unhappy() || city_sentiment().contribution_taxes >= 0) {
        return 0;
    }
    return std::clamp(city_taxes().tax_percentage - _rules.tax_floor, 0, _rules.tax_step);
}

int governor_care_t::wage_relief() const {
    const auto& finance = city_finance();
    if (!unhappy() || finance.treasury() <= 0) {
        return 0;
    }
    return finance.wages < finance.wages_kingdome + _rules.wages_over ? 1 : 0;
}

tile2i governor_care_t::housing_center() {
    int houses = 0;
    int sum_x = 0;
    int sum_y = 0;
    buildings_house_do([&](building_house* house) {
        if (!house->base.is_main() || house->house_population() <= 0) {
            return;
        }
        ++houses;
        sum_x += house->base.tile.x();
        sum_y += house->base.tile.y();
    });
    return houses ? tile2i(sum_x / houses, sum_y / houses) : tile2i::invalid;
}

const god_state* governor_care_t::worst_god() const {
    const god_state* worst = nullptr;
    for (const god_state* god : city_gods().known_gods()) {
        if (!worst || god->mood < worst->mood
            || (god->mood == worst->mood && god->months_since_festival > worst->months_since_festival)) {
            worst = god;
        }
    }
    return worst;
}

bool governor_care_t::wants_square() const {
    const god_state* god = worst_god();
    const bool needed = city_sentiment().value < _rules.mood_high || (god && god->mood < _rules.god_low);
    return needed && _rules.square_radius > 0 && scenario().building_allowed(BUILDING_FESTIVAL_SQUARE)
           && !city_building_stats().count_total(BUILDING_FESTIVAL_SQUARE)
           && city_finance().treasury() >= _rules.square_funds;
}

bool governor_care_t::find_square(const std::function<bool(tile2i)>& reserved, tile2i& corner) const {
    const tile2i center = housing_center();
    if (!center.valid()) {
        return false;
    }
    int best = 0;
    bool found = false;
    for (int dy = -_rules.square_radius; dy <= _rules.square_radius; ++dy) {
        for (int dx = -_rules.square_radius; dx <= _rules.square_radius; ++dx) {
            const tile2i site(center.x() + dx - FESTIVAL_SQUARE_MIDDLE, center.y() + dy - FESTIVAL_SQUARE_MIDDLE);
            if (!map_grid_is_inside(site, vec2i{FESTIVAL_SQUARE_SIZE, FESTIVAL_SQUARE_SIZE})) {
                continue;
            }
            int roads = 0;
            bool fits = true;
            for (int i = 0; i < FESTIVAL_SQUARE_SIZE * FESTIVAL_SQUARE_SIZE && fits; ++i) {
                const int x = i % FESTIVAL_SQUARE_SIZE;
                const int y = i / FESTIVAL_SQUARE_SIZE;
                const tile2i tile(site.x() + x, site.y() + y);
                const bool road = map_terrain_is(tile, TERRAIN_ROAD);
                fits = !map_terrain_is(tile, TERRAIN_BUILDING | TERRAIN_FLOODPLAIN)
                       && (road ? square_road(x, y) : !map_terrain_is(tile, TERRAIN_NOT_CLEAR));
                roads += road;
            }
            const int score = std::max(std::abs(dx), std::abs(dy)) * FESTIVAL_SQUARE_SIZE - roads;
            if (!fits || !roads || (found && score >= best)) {
                continue;
            }
            for (int i = 0; i < FESTIVAL_SQUARE_SIZE * FESTIVAL_SQUARE_SIZE && fits; ++i) {
                fits = !reserved(tile2i(site.x() + i % FESTIVAL_SQUARE_SIZE, site.y() + i / FESTIVAL_SQUARE_SIZE));
            }
            if (fits) {
                found = true;
                best = score;
                corner = site;
            }
        }
    }
    return found;
}

bool governor_care_t::build_square(tile2i corner) const {
    if (!build_mode(BUILDING_ROAD)) {
        return false;
    }
    build_planner& planner = city_planner();
    for (int y = 0; y < FESTIVAL_SQUARE_SIZE; ++y) {
        for (int x = 0; x < FESTIVAL_SQUARE_SIZE; ++x) {
            const tile2i tile(corner.x() + x, corner.y() + y);
            if (square_road(x, y) && !map_terrain_is(tile, TERRAIN_ROAD)) {
                planner.update(tile);
                place(tile);
            }
        }
    }
    if (!build_mode(BUILDING_FESTIVAL_SQUARE)) {
        return false;
    }
    const int view = map_view_orientation();
    const int last = FESTIVAL_SQUARE_SIZE - 1;
    const tile2i end(corner.x() + (view == DIR_2_BOTTOM_RIGHT || view == DIR_4_BOTTOM_LEFT ? last : 0),
      corner.y() + (view == DIR_4_BOTTOM_LEFT || view == DIR_6_TOP_LEFT ? last : 0));
    planner.update(end);
    if (planner.can_be_placed() != CAN_PLACE) {
        return false;
    }
    place(end);
    planner.validate_last_created();
    return city_building_stats().count_total(BUILDING_FESTIVAL_SQUARE) > 0;
}

e_god governor_care_t::festival_god() const {
    const auto& festival = city_festival();
    if (!_rules.festival_funds || festival.planned_size != FESTIVAL_NONE
        || !city_building_stats().count_total(BUILDING_FESTIVAL_SQUARE)
        || city_finance().treasury() < _rules.festival_funds) {
        return GOD_UNKNOWN;
    }
    const god_state* worst = worst_god();
    if (!worst) {
        return GOD_UNKNOWN;
    }
    const bool angry = worst->mood < _rules.god_low && worst->months_since_festival >= _rules.god_festival_months;
    return angry || festival.first_festival_effect_months <= 0 ? worst->type : GOD_UNKNOWN;
}

void governor_care_t::hold_festival(e_god god) const {
    events::emit(event_player_schedule_festival{god, FESTIVAL_SMALL, 0, 0});
}

e_god governor_care_t::neglected_god() const {
    if (!_rules.temple_funds || city_finance().treasury() < _rules.temple_funds || !housing_center().valid()) {
        return GOD_UNKNOWN;
    }
    const god_state* worst = nullptr;
    for (const god_state* god : city_gods().known_gods()) {
        if (god->mood < _rules.god_low && city_gods().coverage_avg(god->type) < _rules.god_coverage
            && scenario().building_allowed(god->static_params().temple_type) && (!worst || god->mood < worst->mood)) {
            worst = god;
        }
    }
    return worst ? worst->type : GOD_UNKNOWN;
}

governor_care_t::sick_house_t governor_care_t::sick_house() const {
    sick_house_t worst{BUILDING_NONE, tile2i::invalid, 0};
    if (!_rules.health_risk) {
        return worst;
    }
    auto note = [&](e_building_type healer, tile2i tile, int risk) {
        if (risk < _rules.health_risk || risk <= worst.risk || !scenario().building_allowed(healer)) {
            return;
        }
        bool covered = false;
        buildings_valid_do([&](building& b) { covered |= calc_maximum_distance(b.tile, tile) <= _rules.health_radius; },
          healer);
        if (!covered) {
            worst = {healer, tile, risk};
        }
    };
    buildings_house_do([&](building_house* house) {
        if (!house->base.is_main() || house->house_population() <= 0) {
            return;
        }
        const auto& housed = house->runtime_data();
        note(BUILDING_PHYSICIAN, house->base.tile, housed.disease_risk);
        note(BUILDING_APOTHECARY, house->base.tile, housed.malaria_risk);
    });
    return worst;
}

void governor_requests_t::hold_export(e_resource resource, int amount) {
    city_resource_handle handle{resource};
    const bool held
      = std::any_of(_held.begin(), _held.end(), [&](const held_export_t& it) { return it.resource == resource; });
    if (!held) {
        if (_held.size() >= _held.capacity()) {
            return;
        }
        _held.push_back({resource, handle.trading_amount()});
    }
    if (handle.trading_amount() < amount) {
        handle.change_trading_amount(amount - handle.trading_amount());
    }
}

void governor_requests_t::release_exports(const svector<e_resource, 8>& asked) {
    svector<held_export_t, 8> kept;
    for (const held_export_t& it : _held) {
        if (std::find(asked.begin(), asked.end(), it.resource) != asked.end()) {
            kept.push_back(it);
            continue;
        }
        city_resource_handle handle{it.resource};
        handle.change_trading_amount(it.keep - handle.trading_amount());
    }
    _held = kept;
}

e_resource governor_requests_t::answer(const governor_care_rules_t& rules) {
    if (!rules.request_funds) {
        return RESOURCE_NONE;
    }
    svector<e_resource, 8> asked;
    e_resource sent = RESOURCE_NONE;
    for (const scenario_request& request : scenario_requests().visible()) {
        if (request.resource == RESOURCE_TROOPS || request.resource == RESOURCE_NONE) {
            continue;
        }
        const bool deben = request.resource == RESOURCE_DEBEN;
        const bool affordable = !deben || city_finance().treasury() >= request.amount + rules.request_funds;
        if (sent == RESOURCE_NONE && affordable && scenario_requests().can_comply(request)
            && scenario_requests().dispatch_event(request.event_id)) {
            sent = request.resource;
            continue;
        }
        const e_trade_status status = city_resource().trade_status[request.resource];
        if (!deben && (status == TRADE_STATUS_EXPORT || status == TRADE_STATUS_EXPORT_SURPLUS)
            && asked.size() < asked.capacity()) {
            hold_export(request.resource, request.resource_amount());
            asked.push_back(request.resource);
        }
    }
    release_exports(asked);
    return sent;
}
