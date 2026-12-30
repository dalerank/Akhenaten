#include "game/governor_care.h"

#include "building/building.h"
#include "building/building_house.h"
#include "building/construction/build_planner.h"
#include "city/buildings.h"
#include "city/city_festival.h"
#include "city/city_finance.h"
#include "city/city_health.h"
#include "city/city_resource.h"
#include "city/city_resource_handle.h"
#include "city/city_kingdome_relations.h"
#include "city/city_labor.h"
#include "city/city_religion.h"
#include "city/city_sentiment.h"
#include "city/city_taxes.h"
#include "core/calc.h"
#include "game/game_events.h"
#include "game/simulation_time.h"
#include "grid/grid.h"
#include "grid/orientation.h"
#include "grid/terrain.h"
#include "io/io_buffer.h"
#include "scenario/request.h"
#include "scenario/scenario.h"

#include <algorithm>
#include <vector>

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

int governor_care_t::wage_saving() const {
    const auto& finance = city_finance();
    return _rules.mood_spare && city_sentiment().value >= _rules.mood_spare && finance.wages > finance.wages_kingdome
             ? 1
             : 0;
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

bool governor_care_t::wrathful(const god_state& god) const {
    return _rules.god_wrath && god.wrath_bolts >= _rules.god_wrath;
}

bool governor_care_t::wants_square() const {
    const god_state* god = worst_god();
    const bool needed = city_sentiment().value < _rules.mood_high || (god && god->mood < _rules.god_low);
    return needed && _rules.square_radius > 0 && scenario().building_allowed(BUILDING_FESTIVAL_SQUARE)
           && !city_building_stats().count_total(BUILDING_FESTIVAL_SQUARE)
           && (city_finance().treasury() >= _rules.square_funds || (god && wrathful(*god)));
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
        || !city_building_stats().count_total(BUILDING_FESTIVAL_SQUARE)) {
        return GOD_UNKNOWN;
    }
    const god_state* worst = worst_god();
    if (!worst || (city_finance().treasury() < _rules.festival_funds && !wrathful(*worst))) {
        return GOD_UNKNOWN;
    }
    const bool angry = worst->mood < _rules.god_low && worst->months_since_festival >= _rules.god_festival_months;
    return angry || festival.first_festival_effect_months <= 0 ? worst->type : GOD_UNKNOWN;
}

void governor_care_t::hold_festival(e_god god) const {
    events::emit(event_player_schedule_festival{god, FESTIVAL_SMALL, 0, 0});
}

bool governor_care_t::wants_gift() const {
    const auto& goal = scenario().win_criteria.kingdom;
    const city_kingdome_t& kingdome = city_kingdome();
    return _rules.gift_savings && goal.target() && kingdome.rating < goal.goal + _rules.gift_margin
           && !kingdome.gift_overdose_penalty && kingdome.personal_savings >= _rules.gift_savings;
}

void governor_care_t::send_gift() const {
    events::emit(event_send_gift_to_kingdome{_rules.gift_size});
}

int governor_care_t::salary_rank() const {
    if (!_rules.gift_salary) {
        return -1;
    }
    const auto& goal = scenario().win_criteria.kingdom;
    const bool saving = goal.target() && city_kingdome().rating < goal.goal + _rules.gift_margin
                        && city_finance().treasury() >= _rules.gift_salary_funds
                        && simtime().month < simulation_time_t::months_in_year - 1;
    return saving ? _rules.gift_salary : 0;
}

e_god governor_care_t::neglected_god() const {
    if (!_rules.temple_funds || !housing_center().valid()) {
        return GOD_UNKNOWN;
    }
    const bool rich = city_finance().treasury() >= _rules.temple_funds;
    const god_state* worst = nullptr;
    for (const god_state* god : city_gods().known_gods()) {
        if ((rich || wrathful(*god)) && god->mood < _rules.god_low
            && city_gods().coverage_avg(god->type) < _rules.god_coverage
            && scenario().building_allowed(god->static_params().temple_type) && (!worst || god->mood < worst->mood)) {
            worst = god;
        }
    }
    return worst ? worst->type : GOD_UNKNOWN;
}

governor_care_t::sick_house_t governor_care_t::uncovered_houses() const {
    sick_house_t best{BUILDING_NONE, tile2i::invalid, 0};
    if (!_rules.cover_houses) {
        return best;
    }
    for (const e_building_type healer : {BUILDING_PHYSICIAN, BUILDING_APOTHECARY}) {
        if (!scenario().building_allowed(healer)) {
            continue;
        }
        std::vector<tile2i> bare;
        buildings_house_do([&](building_house* house) {
            const auto& housed = house->runtime_data();
            const int served = healer == BUILDING_PHYSICIAN ? housed.physician : housed.apothecary;
            if (house->base.is_main() && house->house_population() > 0 && !served) {
                bare.push_back(house->base.tile);
            }
        });
        buildings_valid_do(
          [&](building& b) {
              if (b.num_workers > 0) {
                  return;
              }
              bare.erase(std::remove_if(bare.begin(), bare.end(),
                           [&](tile2i tile) { return calc_maximum_distance(b.tile, tile) <= _rules.cover_radius; }),
                bare.end());
          },
          healer);
        for (const tile2i& tile : bare) {
            const int near = (int)std::count_if(bare.begin(), bare.end(),
              [&](tile2i other) { return calc_maximum_distance(tile, other) <= _rules.cover_radius; });
            if (near >= _rules.cover_houses && near > best.risk) {
                best = {healer, tile, near};
            }
        }
        if (best.healer != BUILDING_NONE) {
            return best;
        }
    }
    return best;
}

void governor_care_t::forget_started(healer_sites_t& fresh, int day) const {
    fresh.erase(std::remove_if(fresh.begin(), fresh.end(),
                  [&](const healer_site_t& it) { return day - it.day >= _rules.malaria_grace_days; }),
      fresh.end());
}

governor_care_t::sick_house_t governor_care_t::malaria_danger(healer_sites_t& fresh, int day) const {
    sick_house_t worst{BUILDING_NONE, tile2i::invalid, 0};
    if (!_rules.malaria_months || !scenario().building_allowed(BUILDING_APOTHECARY)) {
        return worst;
    }
    forget_started(fresh, day);
    const auto reaches
      = [&](tile2i from, tile2i to) { return calc_maximum_distance(from, to) <= _rules.malaria_reach; };
    std::vector<tile2i> healers;
    buildings_valid_do([&](building& b) { healers.push_back(b.tile); }, BUILDING_APOTHECARY);

    struct home_t {
        tile2i tile;
        int people;
        int counted;
    };
    std::vector<home_t> homes;
    std::vector<tile2i> sources;
    buildings_house_do([&](building_house* house) {
        const tile2i tile = house->base.tile;
        if (!house->base.is_main() || house->house_population() <= 0) {
            return;
        }
        homes.push_back({tile, house->house_population(), -1});
        const int close
          = (int)std::count_if(healers.begin(), healers.end(), [&](tile2i it) { return reaches(it, tile); });
        if (close >= _rules.malaria_healers) {
            return;
        }
        const bool near = close > 0 || house->runtime_data().apothecary > 0;
        const int months = city_health().months_to_malaria(*house);
        if (months >= 0 && months <= (near ? _rules.malaria_months_near : _rules.malaria_months)
            && std::none_of(fresh.begin(), fresh.end(),
              [&](const healer_site_t& it) { return it.type == BUILDING_APOTHECARY && reaches(it.tile, tile); })) {
            sources.push_back(tile);
        }
    });

    const int radius = std::max(0, city_health().malaria_radius());
    std::vector<std::vector<int>> victims(sources.size());
    for (size_t i = 0; i < sources.size(); ++i) {
        for (size_t home = 0; home < homes.size(); ++home) {
            if (calc_maximum_distance(sources[i], homes[home].tile) <= radius) {
                victims[i].push_back((int)home);
            }
        }
    }
    for (size_t center = 0; center < sources.size(); ++center) {
        int people = 0;
        for (size_t i = 0; i < sources.size(); ++i) {
            if (!reaches(sources[center], sources[i])) {
                continue;
            }
            for (const int home : victims[i]) {
                people += homes[home].counted == (int)center ? 0 : homes[home].people;
                homes[home].counted = (int)center;
            }
        }
        if (people >= _rules.malaria_people && people > worst.risk) {
            worst = {BUILDING_APOTHECARY, sources[center], people};
        }
    }
    return worst;
}

governor_care_t::sick_house_t governor_care_t::densest(e_building_type type, const std::vector<home_t>& homes,
  int radius) {
    sick_house_t best{BUILDING_NONE, tile2i::invalid, 0};
    for (const home_t& center : homes) {
        int people = 0;
        bool urgent = false;
        for (const home_t& home : homes) {
            if (calc_maximum_distance(center.tile, home.tile) <= radius) {
                people += home.people;
                urgent |= home.urgent;
            }
        }
        if (urgent && people > best.risk) {
            best = {type, center.tile, people};
        }
    }
    return best;
}

governor_care_t::sick_house_t governor_care_t::lawless_houses() const {
    sick_house_t worst{BUILDING_NONE, tile2i::invalid, 0};
    if (!_rules.crime_risk || !scenario().building_allowed(BUILDING_POLICE_STATION)) {
        return worst;
    }
    for (const int reach : {_rules.crime_radius, _rules.crime_radius / 2}) {
        std::vector<tile2i> stations;
        buildings_valid_do([&](building& b) { stations.push_back(b.tile); }, BUILDING_POLICE_STATION);
        std::vector<home_t> homes;
        buildings_house_do([&](building_house* house) {
            const tile2i tile = house->base.tile;
            if (house->base.is_main() && house->house_population() > 0
                && house->runtime_data().crime_risk >= _rules.crime_risk
                && std::none_of(stations.begin(), stations.end(),
                  [&](tile2i station) { return calc_maximum_distance(station, tile) <= reach; })) {
                homes.push_back({tile, house->house_population(), true});
            }
        });
        worst = densest(BUILDING_POLICE_STATION, homes, reach);
        if (worst.risk >= _rules.crime_people) {
            return worst;
        }
    }
    return {BUILDING_NONE, tile2i::invalid, 0};
}

tile2i governor_care_t::unblessed_houses(e_god god) const {
    std::vector<home_t> homes;
    buildings_house_do([&](building_house* house) {
        const auto& housed = house->runtime_data();
        const uint8_t blessed[]
          = {housed.temple_osiris, housed.temple_ra, housed.temple_ptah, housed.temple_seth, housed.temple_bast};
        if (house->base.is_main() && house->house_population() > 0 && god < MAX_GODS && !blessed[god]) {
            homes.push_back({house->base.tile, house->house_population(), true});
        }
    });
    return densest(BUILDING_NONE, homes, _rules.service_gap).tile;
}

governor_care_t::sick_house_t governor_care_t::unreached_sick(const healer_sites_t& fresh) const {
    for (const e_building_type healer : {BUILDING_PHYSICIAN, BUILDING_APOTHECARY}) {
        if (!scenario().building_allowed(healer)) {
            continue;
        }
        std::vector<tile2i> starting;
        for (const healer_site_t& site : fresh) {
            if (site.type == healer) {
                starting.push_back(site.tile);
            }
        }
        buildings_valid_do(
          [&](building& b) {
              if (!b.num_workers) {
                  starting.push_back(b.tile);
              }
          },
          healer);
        std::vector<home_t> homes;
        buildings_house_do([&](building_house* house) {
            const auto& housed = house->runtime_data();
            const tile2i tile = house->base.tile;
            const bool physician = healer == BUILDING_PHYSICIAN;
            const bool sick = (physician ? housed.disease_risk : housed.malaria_risk) >= _rules.health_risk;
            const int served = physician ? housed.physician : housed.apothecary;
            if (house->base.is_main() && house->house_population() > 0 && !served
                && std::none_of(starting.begin(), starting.end(),
                  [&](tile2i site) { return calc_maximum_distance(site, tile) <= _rules.health_radius; })) {
                homes.push_back({tile, house->house_population(), sick});
            }
        });
        const sick_house_t worst = densest(healer, homes, _rules.health_radius);
        if (worst.healer != BUILDING_NONE && worst.risk >= _rules.health_people) {
            return worst;
        }
    }
    return {BUILDING_NONE, tile2i::invalid, 0};
}

governor_care_t::sick_house_t governor_care_t::sick_house(const healer_sites_t& fresh) const {
    sick_house_t worst{BUILDING_NONE, tile2i::invalid, 0};
    if (!_rules.health_risk) {
        return worst;
    }
    if (_rules.service_gap) {
        return unreached_sick(fresh);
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

void governor_requests_t::stockpile(const svector<e_resource, 8>& wanted) {
    svector<e_resource, 8> kept;
    for (e_resource resource : _stockpiled) {
        if (std::find(wanted.begin(), wanted.end(), resource) != wanted.end()) {
            kept.push_back(resource);
        } else if (city_resource().is_stockpiled(resource)) {
            city_resource().toggle_stockpiled(resource);
        }
    }
    for (e_resource resource : wanted) {
        if (!city_resource().is_stockpiled(resource)) {
            city_resource().toggle_stockpiled(resource);
            kept.push_back(resource);
        }
    }
    _stockpiled = kept;
}

void governor_requests_t::release() {
    release_exports({});
    stockpile({});
}

bool governor_requests_t::wants(e_resource resource) const {
    return std::find(_stockpiled.begin(), _stockpiled.end(), resource) != _stockpiled.end();
}

e_building_type governor_requests_t::producer_of(e_resource resource) {
    e_building_type producer = BUILDING_NONE;
    building_static_params::for_each([&](const building_static_params& params) {
        const bool produces = params.output.resource == resource && scenario().building_allowed(params.type);
        if (producer == BUILDING_NONE && produces) {
            producer = params.type;
        }
    });
    return producer;
}

int governor_requests_t::monthly_output(e_resource resource, bool staffed, tile2i& last_site) {
    int output = 0;
    buildings_valid_do([&](building& b) {
        if (b.output.resource != resource || b.progress_max <= 0 || !b.dcast_industry()) {
            return;
        }
        last_site = b.tile;
        output += b.dcast()->ready_production() * simulation_time_t::days_in_month
                  * (staffed ? b.num_workers : b.max_workers) / b.progress_max;
    });
    return output;
}

tile2i governor_requests_t::farmland_near(tile2i center) {
    tile2i nearest = center;
    int best = 0;
    buildings_valid_do([&](building& b) {
        const int distance = calc_maximum_distance(b.tile, center);
        if (b.is_farm() && (nearest == center || distance < best)) {
            nearest = b.tile;
            best = distance;
        }
    });
    return nearest;
}

bool governor_requests_t::has_supply(e_resource raw, int output, int missing) {
    tile2i site;
    return city_resource().trade_status[raw] == TRADE_STATUS_IMPORT || city_resource().stored(raw) >= missing
           || monthly_output(raw, false, site) > output;
}

bool governor_requests_t::runs_late(const scenario_request& request, const governor_care_rules_t& rules) {
    tile2i site;
    const int missing = request.resource_amount() - city_resource().stored(request.resource);
    const int months = std::max(0, request.months_to_comply - rules.request_margin);
    return missing >= monthly_output(request.resource, true, site) * months;
}

governor_producer_site_t governor_requests_t::missing_producer(const governor_care_rules_t& rules) const {
    if (!rules.request_radius || city_finance().treasury() < rules.request_funds
        || city_labor().workers_needed > rules.request_shortage) {
        return {};
    }
    for (const scenario_request& request : scenario_requests().visible()) {
        if (!wants(request.resource)) {
            continue;
        }
        tile2i center = governor_care_t::housing_center();
        const int missing = request.resource_amount() - city_resource().stored(request.resource);
        const int output = monthly_output(request.resource, false, center);
        if (missing <= output * request.months_to_comply) {
            continue;
        }
        e_resource resource = request.resource;
        e_building_type producer = producer_of(resource);
        if (producer == BUILDING_NONE) {
            continue;
        }
        const e_resource raw = building_static_params::get(producer).input.resource;
        if (raw != RESOURCE_NONE && !has_supply(raw, output, missing)) {
            resource = raw;
            producer = producer_of(raw);
            if (producer != BUILDING_NONE && building_static_params::get(producer).flags.is_farm) {
                center = farmland_near(center);
            } else {
                monthly_output(raw, false, center);
            }
        }
        if (producer != BUILDING_NONE && center.valid()) {
            return {producer, resource, center};
        }
    }
    return {};
}

void governor_requests_t::bind(io_buffer* iob) {
    const bool read = iob->is_read_access();
    const svector<held_export_t, 8> held = _held;
    const svector<e_resource, 8> stockpiled = _stockpiled;
    if (read) {
        reset();
    }
    for (int i = 0; i < 8; ++i) {
        uint8_t resource = i < (int)held.size() ? (uint8_t)held[i].resource : (uint8_t)RESOURCE_NONE;
        int32_t keep = i < (int)held.size() ? held[i].keep : 0;
        iob->bind_u8(resource);
        iob->bind_i32(keep);
        if (read && resource != RESOURCE_NONE && resource < RESOURCES_MAX) {
            _held.push_back({(e_resource)resource, keep});
        }
    }
    for (int i = 0; i < 8; ++i) {
        uint8_t resource = i < (int)stockpiled.size() ? (uint8_t)stockpiled[i] : (uint8_t)RESOURCE_NONE;
        iob->bind_u8(resource);
        if (read && resource != RESOURCE_NONE && resource < RESOURCES_MAX) {
            _stockpiled.push_back((e_resource)resource);
        }
    }
}

e_resource governor_requests_t::answer(const governor_care_rules_t& rules) {
    if (!rules.request_funds) {
        release();
        return RESOURCE_NONE;
    }
    svector<e_resource, 8> asked;
    svector<e_resource, 8> wanted;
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
        if (!deben && wanted.size() < wanted.capacity()
            && std::find(wanted.begin(), wanted.end(), request.resource) == wanted.end()
            && (wants(request.resource) || runs_late(request, rules))) {
            wanted.push_back(request.resource);
        }
        const e_trade_status status = city_resource().trade_status[request.resource];
        if (!deben && (status == TRADE_STATUS_EXPORT || status == TRADE_STATUS_EXPORT_SURPLUS)
            && asked.size() < asked.capacity()) {
            hold_export(request.resource, request.resource_amount());
            asked.push_back(request.resource);
        }
    }
    release_exports(asked);
    stockpile(wanted);
    return sent;
}
