#include "game/reference_governor.h"

#include "building/building.h"
#include "building/building_house.h"
#include "building/building_static_params.h"
#include "building/construction/build_planner.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_finance.h"
#include "city/city_labor.h"
#include "city/city_population.h"
#include "city/city_religion.h"
#include "city/city_resource.h"
#include "city/map.h"
#include "core/calc.h"
#include "city/city_kingdome_relations.h"
#include "city/ratings.h"
#include "game/governor_journal.h"
#include "game/reference_playthrough.h"
#include "grid/building.h"
#include "grid/grid.h"
#include "grid/road_access.h"
#include "grid/routing/routing.h"
#include "grid/terrain.h"
#include "grid/water.h"
#include "scenario/scenario.h"

#include <algorithm>

e_building_type reference_governor_t::divine_building(e_building_type type) const {
    e_building_type best = BUILDING_NONE;
    int lowest = 0;
    for (const god_state* god : city_gods().known_gods()) {
        const auto& params = god->static_params();
        const e_building_type holy
          = building_static_params::get(type).flags.is_shrine ? params.shrine_type : params.temple_type;
        const int coverage = city_gods().coverage_avg(god->type);
        if (scenario().building_allowed(holy) && (best == BUILDING_NONE || coverage < lowest)) {
            best = holy;
            lowest = coverage;
        }
    }
    return best;
}

tile2i reference_governor_t::slot_tile(const governor_district_t::slot_t& slot) const {
    const auto moved = std::find_if(_shrines.begin(), _shrines.end(),
      [&](const shrine_t& shrine) { return shrine.slot == slot.tile; });
    return moved != _shrines.end() ? moved->tile : slot.tile;
}

bool reference_governor_t::stands(const governor_district_t::slot_t& slot) const {
    const building* b = building_get(map_building_at(slot_tile(slot)));
    if (!b || !b->is_valid()) {
        return false;
    }
    if (!slot.service.god) {
        return b->type == slot.service.building;
    }
    const auto& wanted = building_static_params::get(slot.service.building).flags;
    const auto& flags = building_static_params::get(b->type).flags;
    return wanted.is_shrine ? flags.is_shrine : flags.is_temple;
}

bool reference_governor_t::affordable(e_building_type type, int reserve) const {
    return city_finance().treasury() >= building_static_params::get(type).get_cost() + reserve + _hold;
}

std::vector<tile2i> reference_governor_t::find_docks(reference_playthrough_t& ref) {
    std::vector<tile2i> docks;
    if (!_rules.works.people || !scenario().building_allowed(BUILDING_DOCK) || !ref.enter_build_mode(BUILDING_DOCK)) {
        return docks;
    }
    const int size = building_static_params::get(BUILDING_DOCK).building_size;
    const tile2i river = scenario().map.river_entry_point;
    const tile2i middle = nearest_source(_ground.middle());
    if (!river.valid() || !middle.valid()) {
        ref.exit_build_mode();
        return docks;
    }
    _ground.spread([](tile2i) { return false; });
    routing().calculate_distances_water_boat(river);
    struct shore_t {
        tile2i tile;
        int cost;
    };
    std::vector<shore_t> shore;
    for (int y = 0; y < map_grid_height(); ++y) {
        for (int x = 0; x < map_grid_width(); ++x) {
            const tile2i tile(x, y);
            tile2i water;
            tile2i from = tile2i::invalid;
            if (governor_ground_t::inside(tile) && map_water_tile_next_to(tile, size, water)
                && routing().distance(water) > 0 && _ground.link(tile, size, from) >= 0) {
                int cramped = 0;
                const int gap = _rules.works.dock_room ? _rules.district.works_gap : 0;
                for (int dy = -gap; dy < size + gap && gap; ++dy) {
                    for (int dx = -gap; dx < size + gap; ++dx) {
                        const tile2i near(x + dx, y + dy);
                        cramped += !governor_ground_t::inside(near) || !_ground.buildable(near);
                    }
                }
                shore.push_back({tile, calc_maximum_distance(tile, middle)
                                         + routing().distance(water) / std::max(1, _rules.works.sail_tiles)
                                         + cramped / std::max(1, _rules.works.dock_room)});
            }
        }
    }
    std::stable_sort(shore.begin(), shore.end(), [](const shore_t& a, const shore_t& b) { return a.cost < b.cost; });
    for (size_t i = 0; i < shore.size() && (int)docks.size() < std::max(1, _rules.works.docks); ++i) {
        const shore_t site = shore[i];
        const bool crowded = std::any_of(docks.begin(), docks.end(),
          [&](const tile2i& dock) { return calc_maximum_distance(dock, site.tile) <= size + 1; });
        city_planner().update(site.tile);
        if (!crowded && city_planner().can_be_placed() == CAN_PLACE) {
            docks.push_back(site.tile);
            report(ref, "district", "dock site %d,%d", site.tile.x(), site.tile.y());
            if (docks.size() == 1) {
                std::stable_sort(shore.begin(), shore.end(), [&](const shore_t& a, const shore_t& b) {
                    return calc_maximum_distance(a.tile, docks.front()) < calc_maximum_distance(b.tile, docks.front());
                });
                i = 0;
            }
        }
    }
    ref.exit_build_mode();
    return docks;
}

tile2i reference_governor_t::nearest_source(tile2i middle) const {
    tile2i best = middle;
    int shortest = 0;
    for (int y = 0; y < map_grid_height() && middle.valid(); ++y) {
        for (int x = 0; x < map_grid_width(); ++x) {
            const tile2i tile(x, y);
            const int length = calc_maximum_distance(tile, middle);
            if (_ground.buildable(tile) && (!shortest || length < shortest)
                && touches_terrain(tile, 1, TERRAIN_ROCK | TERRAIN_ORE)) {
                best = tile;
                shortest = length;
            }
        }
    }
    return best;
}

tile2i reference_governor_t::city_center() const {
    return _districts.planned() ? _districts.all().front().center() : governor_care_t::housing_center();
}

governor_ground_t& reference_governor_t::ground_near(tile2i tile) {
    const auto near = [tile](const governor_ground_t& ground) {
        for (int dy = -1; dy <= 1; ++dy) {
            for (int dx = -1; dx <= 1; ++dx) {
                if (ground.reachable(tile2i(tile.x() + dx, tile.y() + dy))) {
                    return true;
                }
            }
        }
        return false;
    };
    if (near(_ground)) {
        return _ground;
    }
    for (shore_t& shore : _shores) {
        if (near(shore.ground)) {
            return shore.ground;
        }
    }
    return _outskirts;
}

bool reference_governor_t::known_land(tile2i tile) const {
    return _ground.reachable(tile) || _outskirts.reachable(tile)
           || std::any_of(_shores.begin(), _shores.end(),
             [&](const shore_t& shore) { return shore.ground.reachable(tile); });
}

bool reference_governor_t::place_ferry(reference_playthrough_t& ref, const governor_crossing_t::site_t& site,
  governor_ground_t& ground) {
    tile2i from = tile2i::invalid;
    ground.link(site.near_bank, 2, from);
    const std::vector<tile2i> road = ground.path(from);
    reference_row_t row = {};
    row.building = BUILDING_FERRY;
    row.x = site.near_bank.x();
    row.y = site.near_bank.y();
    row.x2 = site.far_bank.x();
    row.y2 = site.far_bank.y();
    reference_playthrough_t::row_state state = {};
    const bool ready = ref.enter_build_mode(BUILDING_FERRY);
    const xstring err = ready ? ref.place_building(row, state) : xstring("not_allowed");
    ref.exit_build_mode();
    governor_journal().placed(BUILDING_FERRY, site.near_bank, err.empty());
    if (!err.empty()) {
        report(ref, "crossing", "refused %d,%d %d,%d %s", row.x, row.y, row.x2, row.y2, err.c_str());
        return false;
    }
    ref.lay_road(road);
    ref.lay_road({site.road});
    report(ref, "crossing", "ferry %d,%d to %d,%d road=%d funds=%d", row.x, row.y, row.x2, row.y2, (int)road.size(),
      city_finance().treasury());
    return true;
}

void reference_governor_t::cross_water(reference_playthrough_t& ref) {
    const tile2i entry = city_map().entry_point;
    _outskirts.survey(entry);
    _ground.survey(entry);
    governor_crossing_t crossing(_rules.crossing);
    const int people = governor_site_t(_rules.site).population_target();
    for (const governor_crossing_t::site_t& site : crossing.sites(_outskirts, entry, people)) {
        if (place_ferry(ref, site, _outskirts)) {
            _landing = site.road;
            _ferry = {site.near_bank, site.far_bank};
            _ground.survey(_landing);
            return;
        }
    }
}

bool reference_governor_t::cross_to_source(reference_playthrough_t& ref, e_building_type type,
  const std::function<bool(tile2i)>& fits) {
    if ((int)_shores.size() >= _rules.crossing.sources || !_ground.surveyed()
        || !affordable(BUILDING_FERRY, _rules.crossing.source_funds)
        || !affordable(type, _rules.crossing.source_funds)) {
        return false;
    }
    governor_crossing_t crossing(_rules.crossing);
    const std::vector<governor_crossing_t::site_t> sites
      = crossing.toward(_ground, fits, [this](tile2i tile) { return known_land(tile); });
    for (const governor_crossing_t::site_t& site : sites) {
        if (place_ferry(ref, site, _ground)) {
            shore_t shore{{site.near_bank, site.far_bank}, site.road};
            shore.ground.survey(site.road);
            _shores.push_back(std::move(shore));
            report(ref, "crossing", "source %s across %d,%d", e_building_type_tokens.name(type), site.road.x(),
              site.road.y());
            return true;
        }
    }
    if (!sites.empty()) {
        report(ref, "crossing", "no_ferry for %s", e_building_type_tokens.name(type));
    }
    return false;
}

void reference_governor_t::keep_ferries(reference_playthrough_t& ref) {
    if (_landing.valid()) {
        keep_ferry(ref, _ferry);
    }
    for (const shore_t& shore : _shores) {
        if (ref.built_today()) {
            return;
        }
        keep_ferry(ref, shore.ferry);
    }
}

void reference_governor_t::keep_ferry(reference_playthrough_t& ref, const std::array<tile2i, 2>& ferry) {
    const auto landing_at = [](tile2i tile) {
        const building* b = building_get(map_building_at(tile));
        return b && b->is_valid() && b->type == BUILDING_FERRY ? (int)b->id : 0;
    };
    const int near_id = landing_at(ferry[0]);
    const int far_id = landing_at(ferry[1]);
    if (!near_id || !far_id) {
        const tile2i standing = near_id ? ferry[0] : ferry[1];
        const tile2i missing = near_id ? ferry[1] : ferry[0];
        reference_row_t row = {};
        row.building = BUILDING_FERRY;
        row.x = standing.x();
        row.y = standing.y();
        row.x2 = missing.x();
        row.y2 = missing.y();
        clear_ruin(ref, missing, 2);
        reference_playthrough_t::row_state state = {};
        xstring err = "not_allowed";
        if (!near_id && !far_id) {
            clear_ruin(ref, standing, 2);
        }
        if (ref.enter_build_mode(BUILDING_FERRY)) {
            if (near_id || far_id) {
                city_planner().update(standing);
                city_planner().can_be_placed();
                err = ref.place_partner_landing(row, near_id + far_id);
            } else {
                err = ref.place_building(row, state);
            }
        }
        ref.exit_build_mode();
        ref._built_today = true;
        report(ref, "crossing", "rebuilt landing %d,%d %s", row.x2, row.y2, err.c_str());
        return;
    }
    if (city_population().current < _rules.crossing.guard_people) {
        return;
    }
    for (const tile2i& landing : ferry) {
        if (!covered(landing, BUILDING_ARCHITECT_POST, _rules.collapse_cover_radius)
            && place_linked(ref, {BUILDING_ARCHITECT_POST, landing, _rules.collapse_cover_radius - 1, _rules.town.link,
                                   _rules.town.link_cost})) {
            return;
        }
    }
}

void reference_governor_t::plan_districts(reference_playthrough_t& ref) {
    const tile2i entry = _landing.valid() ? _landing : city_map().entry_point;
    _docks = find_docks(ref);
    const int target = governor_site_t(_rules.site).population_target();
    _districts.plan(_rules.district, _ground, target, entry, _docks);
    for (const governor_district_t& district : _districts.all()) {
        report(ref, "district", "planned %d,%d %dx%d lots=%d services=%d streets=%d", district.corner.x(),
          district.corner.y(), district.size.x, district.size.y, (int)district.lots.size(), (int)district.slots.size(),
          (int)district.streets.size());
        for (const e_building_type type : district.missing) {
            report(ref, "district", "no_slot for %s at %d,%d", e_building_type_tokens.name(type), district.corner.x(),
              district.corner.y());
        }
    }
}

void reference_governor_t::build_streets(reference_playthrough_t& ref, const governor_district_t& district) {
    std::vector<tile2i> missing;
    for (const tile2i& tile : district.streets) {
        if (governor_ground_t::clear(tile)) {
            missing.push_back(tile);
        }
    }
    if (missing.empty()) {
        return;
    }
    const int funds = city_finance().treasury();
    const bool laid = ref.lay_road(missing);
    report(ref, "district", "%s %d road tiles at %d,%d cost=%d", laid ? "laid" : "laid in part", (int)missing.size(),
      district.corner.x(), district.corner.y(), funds - city_finance().treasury());
}

void reference_governor_t::clear_ruin(reference_playthrough_t& ref, tile2i tile, int size) {
    for (int i = 0; i < size * size; ++i) {
        if (map_terrain_is(tile2i(tile.x() + i % size, tile.y() + i / size), TERRAIN_RUBBLE)) {
            ref.clear_tile(tile, size);
            report(ref, "district", "cleared %d,%d", tile.x(), tile.y());
            return;
        }
    }
}

bool reference_governor_t::place_shrine(reference_playthrough_t& ref, e_building_type type,
  const governor_district_t& district, const governor_district_t::slot_t& slot) {
    governor_journal_t::scope_t scope(e_journal_rule_shrines, type, {{"people", district.population()}});
    const auto spare = [&](tile2i tile) {
        return tile == slot.tile || district.holds_lot(tile)
               || (!keeps_free(type, tile) && !_districts.reserved(tile) && !_districts.source(tile)
                   && !_districts.works(tile) && !ref.planned_at(tile));
    };
    const int radius = std::max(district.size.x, district.size.y) / 2 + district.depth + 1;
    const tile2i site = governor_shrines_t(_rules.site.shrines).site(district.center(), radius, spare);
    if (!site.valid()) {
        governor_journal().outcome(e_journal_outcome_no_site);
        return false;
    }
    if (!ref.place_building_at(type, site)) {
        return false;
    }
    _shrines.erase(std::remove_if(_shrines.begin(), _shrines.end(),
                     [&](const shrine_t& shrine) { return shrine.slot == slot.tile; }),
      _shrines.end());
    _shrines.push_back({slot.tile, site});
    report(ref, "district", "placed %s at %d,%d for uncovered homes people=%d", e_building_type_tokens.name(type),
      site.x(), site.y(), district.population());
    return true;
}

int reference_governor_t::place_architect(reference_playthrough_t& ref, const std::function<bool(building&)>& wanted,
  int people, const std::function<int(const governor_architects_t::target_t&)>& place) {
    governor_journal_t::scope_t scope(e_journal_rule_architects, BUILDING_ARCHITECT_POST, {{"people", people}});
    const governor_architects_t architects(_rules.site.architects);
    const auto untried = [&](building& b) {
        return std::none_of(_architect_targets.begin(), _architect_targets.end(), [&](const architect_t& it) {
            return it.bid == (int)b.id && (!architects.retry_days() || _day - it.day < architects.retry_days());
        });
    };
    const governor_architects_t::choice_t choice
      = architects.choose(wanted, [this](building& post) { return architect_waits(post); }, untried);
    governor_journal().why({{"uncovered", choice.uncovered}, {"pending", choice.pending}});
    if (choice.targets.empty()) {
        governor_journal().outcome(e_journal_outcome_waiting);
        return 0;
    }
    const int gap = std::min(_rules.care.service_gap, architects.place_radius() + 1);
    const auto build = [&](const governor_architects_t::target_t& target) {
        return place ? place(target)
                     : place_linked(ref, {BUILDING_ARCHITECT_POST, target.tile, architects.place_radius(),
                                           _rules.town.link, _rules.town.link_cost});
    };
    for (const governor_architects_t::target_t& target : choice.targets) {
        _apart = gap;
        int bid = build(target);
        if (!bid && gap) {
            _apart = gap / 2;
            bid = build(target);
        }
        _apart = 0;
        if (bid) {
            const tile2i placed = building_get(bid)->tile;
            placed_architect(bid);
            _architect_targets.push_back({target.bid, _day});
            report(ref, "architects", "placed at %d,%d for %d,%d risk=%d uncovered=%d pending=%d", placed.x(),
              placed.y(), target.tile.x(), target.tile.y(), target.risk, choice.uncovered, choice.pending);
            return bid;
        }
    }
    governor_journal().outcome(e_journal_outcome_no_site);
    return 0;
}

bool reference_governor_t::place_district_architect(reference_playthrough_t& ref, const governor_district_t& district) {
    const e_building_type type = BUILDING_ARCHITECT_POST;
    const int place_radius = governor_architects_t(_rules.site.architects).place_radius();
    const tile2i center = district.center();
    const int radius = std::max(district.size.x, district.size.y) / 2 + district.depth + 1;
    const auto spare = [&](tile2i tile) {
        const bool slot = std::any_of(district.slots.begin(), district.slots.end(),
          [&](const governor_district_t::slot_t& it) { return it.tile == tile && it.service.building == type; });
        return slot
               || (!keeps_free(type, tile) && !_districts.reserved(tile) && !_districts.source(tile)
                   && !_districts.works(tile) && !ref.planned_at(tile));
    };
    const auto place = [&](const governor_architects_t::target_t& target) {
        for (int distance = 1; distance <= place_radius; ++distance) {
            for (int dy = -distance; dy < target.size + distance; ++dy) {
                for (int dx = -distance; dx < target.size + distance; ++dx) {
                    const tile2i tile(target.tile.x() + dx, target.tile.y() + dy);
                    if (governor_architects_t::gap(tile, 1, target.tile, target.size) != distance
                        || !governor_site_t::fits(tile, 1) || !map_has_road_access(tile, 1) || !spare(tile)
                        || cuts_off(tile, 1)) {
                        continue;
                    }
                    const int bid = ref.place_building_at(type, tile);
                    if (bid) {
                        return bid;
                    }
                }
            }
        }
        return 0;
    };
    const auto near_center = [&](building& b) { return calc_maximum_distance(b.tile, center) <= radius; };
    return place_architect(ref, near_center, district.population(), place) > 0;
}

bool reference_governor_t::architect_waits(building& post) const {
    const int grace = governor_architects_t(_rules.site.architects).grace_days();
    return post.num_workers == 0 || std::any_of(_architects.begin(), _architects.end(), [&](const architect_t& it) {
        return it.bid == (int)post.id && _day - it.day < grace;
    });
}

void reference_governor_t::placed_architect(int bid) {
    const int grace = governor_architects_t(_rules.site.architects).grace_days();
    _architects.erase(std::remove_if(_architects.begin(), _architects.end(),
                        [&](const architect_t& it) { return it.bid == bid || _day - it.day >= grace; }),
      _architects.end());
    _architects.push_back({bid, _day});
}

void reference_governor_t::build_services(reference_playthrough_t& ref, const governor_district_t& district) {
    const int people = district.population();
    for (const governor_district_t::slot_t& slot : district.slots) {
        const governor_district_service_t& service = slot.service;
        const e_building_type type = service.god ? divine_building(service.building) : service.building;
        const bool by_coverage
          = type == BUILDING_ARCHITECT_POST && governor_architects_t(_rules.site.architects).enabled();
        if (service.on_danger || people < service.people || type == BUILDING_NONE
            || !affordable(type, service.funds + (service.after_goals ? _reserve : 0)) || (!by_coverage && stands(slot))
            || (service.after_goals && !goals_met())) {
            continue;
        }
        if (building_static_params::get(type).flags.is_shrine && governor_shrines_t(_rules.site.shrines).enabled()) {
            if (place_shrine(ref, type, district, slot)) {
                return;
            }
            continue;
        }
        if (by_coverage) {
            if (place_district_architect(ref, district)) {
                return;
            }
            continue;
        }
        if (type != BUILDING_BOOTH && service.streets.empty()) {
            clear_ruin(ref, slot.tile, slot.size);
        }
        governor_journal().why({{"people", people}, {"slot_people", service.people}});
        if (ref.place_building_at(type, slot.tile)) {
            report(ref, "district", "placed %s at %d,%d people=%d", e_building_type_tokens.name(type), slot.tile.x(),
              slot.tile.y(), people);
            return;
        }
    }
}

int reference_governor_t::place_healer(reference_playthrough_t& ref, const governor_care_t::sick_house_t& danger) {
    const int gap = std::min(_rules.care.service_gap, _rules.care.malaria_reach);
    for (int i = 0; i < _opened_districts; ++i) {
        const governor_district_t& district = _districts.all()[i];
        if (!district.covers(danger.tile)) {
            continue;
        }
        for (const governor_district_t::slot_t& slot : district.slots) {
            if (!slot.service.on_danger || slot.service.building != danger.healer || stands(slot)
                || (gap && covered(slot.tile, danger.healer, gap - 1))) {
                continue;
            }
            clear_ruin(ref, slot.tile, slot.size);
            if (const int bid = ref.place_building_at(danger.healer, slot.tile)) {
                return bid;
            }
        }
    }
    return place_close(ref, danger.healer, danger.tile, _rules.care.malaria_reach, gap);
}

void reference_governor_t::check_districts(reference_playthrough_t& ref) {
    if (!_rules.district.inner) {
        return;
    }
    if (!_surveyed) {
        _surveyed = true;
        cross_water(ref);
        if (ref.built_today()) {
            return;
        }
    }
    if (!_districts.planned()) {
        plan_districts(ref);
        _opened_districts = std::min<int>(1, (int)_districts.all().size());
    }
    keep_ferries(ref);
    for (int i = 0; i < _opened_districts && !ref.built_today(); ++i) {
        build_streets(ref, _districts.all()[i]);
        if (!ref.built_today()) {
            build_services(ref, _districts.all()[i]);
        }
    }
}

int reference_governor_t::expected_unemployment() const {
    const auto& labor = city_labor();
    const int people = city_population().current;
    if (!_rules.town.count_newcomers || people <= 0) {
        return labor.unemployment_percentage;
    }
    const int newcomers = city_population().room_in_houses * labor.workers_available / people;
    const int idle = labor.workers_unemployed + newcomers - labor.workers_needed;
    return std::max(0, calc_percentage<int>(idle, labor.workers_available + newcomers));
}

bool reference_governor_t::wants_lots() const {
    return governor_site_t(_rules.site).wants_housing()
           && (city_population().current + city_population().room_in_houses < _rules.town.idle_people
               || expected_unemployment() <= _rules.town.max_unemployment
               || (_rules.town.idle_funds && city_finance().treasury() >= _rules.town.idle_funds
                   && city_labor().unemployment_percentage <= _rules.town.idle_unemployment)
               || (city_labor().unemployment_percentage <= _rules.town.push_unemployment && only_people_missing()));
}

int reference_governor_t::lot_reserve() const {
    return _rules.town.rescue_first && governor_trade_t::rescue_ahead()
             ? 0
             : std::max({_savings, _rules.town.lot_funds, _hold});
}

bool reference_governor_t::only_people_missing() {
    const auto& win = scenario().win_criteria;
    const auto reached = [](const auto& goal, int rating) { return !goal.target() || rating >= goal.goal; };
    return reached(win.culture, city_ratings().culture) && reached(win.prosperity, city_ratings().prosperity)
           && reached(win.kingdom, city_kingdome().rating);
}

void reference_governor_t::check_lots(reference_playthrough_t& ref) {
    if (!wants_lots()) {
        return;
    }
    governor_journal().want(BUILDING_HOUSE_VACANT_LOT);
    governor_journal().why({{"pop", city_population().current}, {"room", city_population().room_in_houses},
      {"unemployment", city_labor().unemployment_percentage}, {"expected", expected_unemployment()},
      {"reserve", lot_reserve()}});
    if (!affordable(BUILDING_HOUSE_VACANT_LOT, lot_reserve())) {
        governor_journal().outcome(e_journal_outcome_no_funds);
        return;
    }
    for (int i = 0; i < _opened_districts; ++i) {
        for (const tile2i& tile : _districts.all()[i].lots) {
            if (map_terrain_is(tile, TERRAIN_BUILDING | TERRAIN_ROAD)) {
                continue;
            }
            clear_ruin(ref, tile, 1);
            if (ref.place_building_at(BUILDING_HOUSE_VACANT_LOT, tile)) {
                return;
            }
        }
    }
    governor_journal().outcome(e_journal_outcome_no_site);
    if (_opened_districts < (int)_districts.all().size() && city_population().current >= _rules.town.open_people
        && city_finance().treasury() >= _rules.town.open_funds + _reserve) {
        const governor_district_t& next = _districts.all()[_opened_districts++];
        report(ref, "district", "opened %d,%d pop=%d funds=%d", next.corner.x(), next.corner.y(),
          city_population().current, city_finance().treasury());
        governor_journal().act(e_journal_rule_districts, "open_district",
          {{"x", next.corner.x()}, {"y", next.corner.y()}, {"pop", city_population().current},
            {"funds", city_finance().treasury()}});
    }
}

building_house* reference_governor_t::spare_home() const {
    const governor_shed_rules_t& rules = _rules.town.shed;
    const int wanted = scenario().win_criteria.population.target() * rules.people / 100;
    const int spare = city_population().current - wanted;
    const tile2i center = city_center();
    std::vector<building_house*> homes;
    buildings_house_do([&](building_house* house) {
        if (house->base.is_main() && house->house_population() > 0) {
            homes.push_back(house);
        }
    });
    building_house* poorest = nullptr;
    const auto poorer = [&](building_house* a, building_house* b) {
        return a->house_level() != b->house_level()
                 ? a->house_level() < b->house_level()
                 : calc_maximum_distance(a->base.tile, center) > calc_maximum_distance(b->base.tile, center);
    };
    for (building_house* house : homes) {
        if (house->house_level() > rules.level || house->house_population() > spare
            || (poorest && !poorer(house, poorest))) {
            continue;
        }
        const auto next_door = [&](building_house* other) {
            return other != house && calc_maximum_distance(other->base.tile, house->base.tile) <= rules.reach;
        };
        if (std::count_if(homes.begin(), homes.end(), next_door) >= rules.neighbours) {
            poorest = house;
        }
    }
    return poorest;
}

void reference_governor_t::check_crowd(reference_playthrough_t& ref) {
    const governor_shed_rules_t& rules = _rules.town.shed;
    const int unemployment = city_labor().unemployment_percentage;
    if (!rules.unemployment || unemployment <= rules.unemployment) {
        _crowded_since = 0;
        return;
    }
    _crowded_since = _crowded_since ? _crowded_since : _day;
    if (_day - _crowded_since < rules.patience || _day < _next_shed_day) {
        return;
    }
    _next_shed_day = _day + rules.days;
    building_house* house = spare_home();
    if (!house) {
        return;
    }
    const tile2i tile = house->base.tile;
    const int people = house->house_population();
    report(ref, "housing", "cleared the home of %d people at %d,%d pop=%d unemployment=%d", people, tile.x(), tile.y(),
      city_population().current, unemployment);
    governor_journal().act(e_journal_rule_housing, "clear_home",
      {{"x", tile.x()}, {"y", tile.y()}, {"people", people}, {"pop", city_population().current},
        {"unemployment", unemployment}});
    ref.clear_tile(tile, house->base.size);
    ref._built_today = true;
}

bool reference_governor_t::cuts_off(tile2i tile, int size) {
    if (!_rules.town.guard_passages || !_districts.planned()) {
        return false;
    }
    governor_ground_t& ground = ground_near(tile);
    const auto barred = [&](tile2i at) { return !governor_ground_t::road(at) && _districts.service(at); };
    ground.spread(barred);
    const int linked = ground.linked();
    ground.spread([&](tile2i at) {
        return barred(at)
               || (at.x() >= tile.x() && at.y() >= tile.y() && at.x() < tile.x() + size && at.y() < tile.y() + size);
    });
    return linked - ground.linked() > size * size + _rules.town.max_sealed;
}

int reference_governor_t::place_close(reference_playthrough_t& ref, e_building_type type, tile2i center, int radius,
  int gap) {
    int bid = 0;
    for (const int apart : {gap, gap / 2}) {
        _apart = apart;
        bid = ref.place_near(type, center, radius, "", true);
        if (!bid && _districts.planned()) {
            bid = place_linked(ref, {type, center, radius, _rules.town.link, _rules.town.link_cost});
        }
        _apart = 0;
        if (bid || !apart) {
            break;
        }
    }
    return bid;
}

bool reference_governor_t::crowds(e_building_type type, tile2i tile) const {
    return _apart && covered(tile, type, _apart - 1);
}

bool reference_governor_t::lane(tile2i tile) const {
    const int step = _rules.town.lane_step;
    if (!step || _docks.empty()) {
        return false;
    }
    const tile2i origin(_docks.front().x() - 1, _docks.front().y() - 1);
    return (tile.x() - origin.x()) % step == 0 || (tile.y() - origin.y()) % step == 0;
}

int reference_governor_t::place_linked(reference_playthrough_t& ref, const placement_t& wish) {
    if (refuses_hire(wish.type)) {
        governor_journal().refused_search(wish.type, wish.center, wish.radius, true);
        return 0;
    }
    int bid = 0;
    for (const bool lanes : {true, false}) {
        for (const e_road_care care : {e_road_clear_of_services, e_road_clear_of_districts, e_road_through_lots}) {
            bid = place_linked(ref, wish, care, lanes);
            if (bid || _sites || !_districts.planned()) {
                return bid;
            }
        }
        if (!_rules.town.lane_step) {
            break;
        }
    }
    return bid;
}

int reference_governor_t::place_linked(reference_playthrough_t& ref, const placement_t& wish, e_road_care care,
  bool lanes) {
    struct site_t {
        int cost;
        int length;
        tile2i tile;
        tile2i from;
    };
    governor_ground_t& ground = ground_near(wish.center);
    const auto barred = [&](tile2i tile) {
        return !governor_ground_t::road(tile)
               && ((care == e_road_clear_of_services && _districts.beside_service(tile))
                   || (care == e_road_through_lots ? _districts.service(tile) : _districts.reserved(tile)));
    };
    ground.spread(barred);
    const int linked = ground.linked();
    const auto& params = building_static_params::get(wish.type);
    const vec2i size = ref.site_size(wish.type);
    const bool doored = wish.door.x || wish.door.y;
    const auto join = [&](tile2i site, tile2i& from) {
        if (!doored) {
            return ground.link(site, size, from);
        }
        from = tile2i(site.x() + wish.door.x, site.y() + wish.door.y);
        return ground.distance(from);
    };
    const bool extracts = params.needs.rock || params.needs.ore || params.needs.shoreline;
    const governor_workforce_rules_t& workforce = _rules.workforce;
    const int housed_penalty = workforce.prefer_housed                          ? workforce.prefer_housed
                               : workforce.unreachable && !_unreachable.empty() ? workforce.unreachable
                                                                                : 0;
    std::vector<int16_t> housed;
    if (housed_penalty && params.laborers.get() && !params.flags.is_farm && wish.type != BUILDING_HOUSE_VACANT_LOT) {
        housed_field(housed);
    }
    const auto unhoused = [&](tile2i from, int length) {
        if (housed.empty() || !from.valid()) {
            return 0;
        }
        int best = -1;
        for (int dy = -length - 1; dy <= length + 1; ++dy) {
            for (int dx = -length - 1; dx <= length + 1; ++dx) {
                const tile2i at(from.x() + dx, from.y() + dy);
                const int value = governor_ground_t::inside(at) ? housed[at.grid_offset()] : -1;
                best = value >= 0 && (best < 0 || value < best) ? value : best;
            }
        }
        return best >= 0 && best <= workforce.reach ? 0 : housed_penalty;
    };
    std::vector<site_t> sites;
    for (int dy = -wish.radius; dy <= wish.radius; ++dy) {
        for (int dx = -wish.radius; dx <= wish.radius; ++dx) {
            const tile2i tile(wish.center.x() + dx, wish.center.y() + dy);
            bool free = governor_ground_t::inside(tile);
            for (int i = 0; i < size.x * size.y && free; ++i) {
                const tile2i at(tile.x() + i % size.x, tile.y() + i / size.x);
                free = governor_ground_t::inside(at) && !_districts.reserved(at) && !lost_site(at)
                       && (!wish.civic || !_districts.works(at)) && (!lanes || extracts || wish.fits || !lane(at))
                       && (extracts || (!_districts.source(at) && (wish.fits || ground.buildable(at))))
                       && !map_terrain_is(at, TERRAIN_BUILDING | TERRAIN_ROAD);
            }
            tile2i from = tile2i::invalid;
            const int length = free ? join(tile, from) : -1;
            if (length < 0 || length > wish.link || (wish.fits && !wish.fits(tile)) || crowds(wish.type, tile)) {
                continue;
            }
            const int worth = wish.worth ? wish.worth(tile) : 0;
            sites.push_back(
              {calc_maximum_distance(wish.center, tile) + length * wish.link_cost - worth + unhoused(from, length),
                length, tile, from});
        }
    }
    std::stable_sort(sites.begin(), sites.end(), [](const site_t& a, const site_t& b) { return a.cost < b.cost; });
    _sites = (int)sites.size();
    journal_search_t search{wish.type, wish.center, wish.radius};
    search.candidates = _sites;
    for (size_t i = 0; i < sites.size() && search.best.size() < search.best.capacity(); ++i) {
        search.best.push_back({sites[i].tile, sites[i].cost});
    }
    if (sites.empty() || !ref.enter_build_mode(wish.type)) {
        search.mode_refused = !sites.empty();
        governor_journal().searched(search);
        return 0;
    }
    const auto seals = [&](site_t& site) {
        ground.spread([&](tile2i tile) {
            return barred(tile)
                   || (tile.x() >= site.tile.x() && tile.y() >= site.tile.y() && tile.x() < site.tile.x() + size.x
                       && tile.y() < site.tile.y() + size.y);
        });
        site.length = join(site.tile, site.from);
        return site.length < 0 || linked - ground.linked() > size.x * size.y + _rules.town.max_sealed;
    };
    int bid = 0;
    const site_t* chosen = nullptr;
    for (const bool open : {true, false}) {
        if (!_rules.town.max_sealed && open) {
            continue;
        }
        for (site_t& site : sites) {
            if (open && site.cost > sites.front().cost + _rules.town.seal_detour) {
                break;
            }
            const bool shut = !bid && (open || doored) && seals(site) && (open || site.length < 0);
            if (!bid && !shut) {
                ++search.tried;
                bid = ref.place_at(wish.type, site.tile);
                chosen = bid ? &site : nullptr;
            }
        }
        if (bid) {
            break;
        }
        ground.spread(barred);
        for (site_t& site : sites) {
            site.length = join(site.tile, site.from);
        }
    }
    ref.exit_build_mode();
    search.placed = bid ? chosen->tile : tile2i::invalid;
    governor_journal().searched(search);
    if (!bid) {
        return 0;
    }
    ref._built_today = true;
    if (chosen->length > 0 && !ref.lay_road(ground.path(chosen->from))) {
        report(ref, "town", "road to %d,%d has gaps", chosen->tile.x(), chosen->tile.y());
    }
    report(ref, "town", "placed %s at %d,%d road=%d pop=%d funds=%d unfilled=%d",
      e_building_type_tokens.name(wish.type), chosen->tile.x(), chosen->tile.y(), chosen->length,
      city_population().current, city_finance().treasury(), city_labor().workers_needed);
    return bid;
}

void reference_governor_t::check_farming(reference_playthrough_t& ref) {
    const governor_farming_t farming(_rules.farming);
    if (_day < _next_farm_day || city_population().current <= 0) {
        return;
    }
    governor_journal().why({{"pop", city_population().current}, {"food_months", city_resource().food_supply_months}});
    if (farming.wants_camp() && affordable(BUILDING_WORK_CAMP, _rules.farming.funds)) {
        const tile2i center = governor_farming_t::farmland_center(_rules.farming.farms);
        _next_farm_day = _day + _rules.farming.days;
        if (!place_linked(ref, {BUILDING_WORK_CAMP, center, _rules.farming.camp_radius, _rules.farming.link,
                                 _rules.farming.link_cost})) {
            refuse(ref, "farming", BUILDING_WORK_CAMP);
            _next_farm_day = _day + _rules.town.retry_days;
        }
        return;
    }
    const e_building_type farm = farming.next_farm();
    if (!farming.wants_farm() || !affordable(farm, _rules.farming.funds)) {
        return;
    }
    _next_farm_day = _day + _rules.farming.days;
    const int size = building_static_params::get(farm).building_size;
    tile2i center = governor_farming_t::farmland_center(_rules.farming.farms);
    if (!center.valid()) {
        center = city_center();
    }
    if (!center.valid()) {
        return;
    }
    placement_t wish{farm, center, map_grid_width(), _rules.farming.link, _rules.farming.link_cost};
    wish.fits = [size](tile2i tile) { return governor_farming_t::arable(tile, size); };
    wish.worth = [](tile2i tile) { return governor_farming_t::fertility(tile) / 4; };
    if (!place_linked(ref, wish)) {
        refuse(ref, "farming", farm);
        _next_farm_day = _day + _rules.town.retry_days;
    }
}

void reference_governor_t::refuse(reference_playthrough_t& ref, pcstr rule, e_building_type type) const {
    governor_journal().why({{"sites", _sites}});
    governor_journal().detail(city_planner().warning().c_str());
    report(ref, rule, "no_site %s sites=%d %s", e_building_type_tokens.name(type), _sites,
      city_planner().warning().c_str());
}

void reference_governor_t::check_town(reference_playthrough_t& ref) {
    const tile2i center = city_center();
    if (_rules.town.services.empty() || _day < _next_town_day || !center.valid()) {
        return;
    }
    const int people = city_population().current;
    for (const governor_town_service_t& service : _rules.town.services) {
        const e_building_type type = service.god ? divine_building(service.building) : service.building;
        if (people < service.people || type == BUILDING_NONE || !scenario().building_allowed(type)
            || (service.after_goals && !goals_met())
            || !affordable(type, service.funds + (service.after_goals ? _reserve : 0))) {
            continue;
        }
        if (type == BUILDING_ARCHITECT_POST && governor_architects_t(_rules.site.architects).enabled()) {
            const auto near_center
              = [&](building& b) { return calc_maximum_distance(b.tile, center) <= _rules.town.radius; };
            if (place_architect(ref, near_center, people)) {
                return;
            }
            continue;
        }
        const int wanted = 1 + (service.every ? (people - service.people) / service.every : 0);
        int standing = city_building_stats().count_total(type);
        if (service.god) {
            standing = 0;
            for (const god_state* god : city_gods().known_gods()) {
                const auto& params = god->static_params();
                standing += city_building_stats().count_total(
                  building_static_params::get(type).flags.is_shrine ? params.shrine_type : params.temple_type);
            }
        }
        if (standing >= wanted) {
            continue;
        }
        governor_journal_t::scope_t scope(e_journal_rule_town, type,
          {{"people", people}, {"wanted", wanted}, {"standing", standing}});
        const e_labor_category category = building_static_params::get(type).labor_category;
        const bool serves = category != LABOR_CATEGORY_INDUSTRY_COMMERCE && category != LABOR_CATEGORY_FOOD_PRODUCTION;
        _apart = standing && serves ? _rules.care.service_gap : 0;
        int bid = 0;
        for (const bool off_works : {true, false}) {
            bid = bid ? bid
                      : place_linked(ref, {type, center, _rules.town.radius, _rules.town.link, _rules.town.link_cost,
                                            {}, {}, off_works});
        }
        _apart = 0;
        if (bid) {
            return;
        }
        _next_town_day = _day + _rules.town.retry_days;
        refuse(ref, "town", type);
    }
}

int reference_governor_t::hamlet_homes(tile2i work) const {
    return (int)std::count_if(_hamlets.begin(), _hamlets.end(), [&](const hamlet_t& it) {
        building* b = it.home.valid() ? building_get(map_building_at(it.home)) : nullptr;
        const bool gone = !b || !b->is_valid() || !b->dcast_house();
        return it.work == work
               && (!gone || !_rules.town.hamlet_rebuild_days || _day < it.day + _rules.town.hamlet_rebuild_days);
    });
}

void reference_governor_t::check_hamlets(reference_playthrough_t& ref) {
    const int busy_people = _rules.town.hamlet_people;
    const bool settles = city_labor().workers_unemployed || (busy_people && city_population().current >= busy_people);
    if (!_rules.town.hamlet_days || _day % _rules.town.hamlet_days || !settles) {
        return;
    }
    building* lonely = nullptr;
    buildings_valid_do([&](building& b) {
        if (!lonely && b.is_main() && b.max_workers > 0 && !b.num_workers && !b.houses_covered && b.has_road_access
            && !b.is_floodplain_farm() && !_districts.reserved(b.tile)
            && hamlet_homes(b.tile) < _rules.town.hamlet_lots) {
            lonely = &b;
        }
    });
    if (!lonely) {
        return;
    }
    governor_journal().why({{"for", e_building_type_tokens.name(lonely->type), "BUILDING_"}, {"x", lonely->tile.x()},
      {"y", lonely->tile.y()}});
    const placement_t wish{BUILDING_HOUSE_VACANT_LOT, lonely->tile, _rules.town.hamlet_radius, 0, 1};
    const int bid = place_linked(ref, wish);
    const bool placed = bid > 0;
    _hamlets.push_back({lonely->tile, placed ? building_get(bid)->tile : tile2i::invalid, _day});
    report(ref, "hamlet", "%s for %s at %d,%d", placed ? "lot" : "no_site", e_building_type_tokens.name(lonely->type),
      lonely->tile.x(), lonely->tile.y());
}

bool reference_governor_t::housed_road(tile2i tile) const {
    const int radius = std::max(1, _rules.workforce.house_radius);
    for (int dy = -radius; dy <= radius; ++dy) {
        for (int dx = -radius; dx <= radius; ++dx) {
            const tile2i at(tile.x() + dx, tile.y() + dy);
            if (!governor_ground_t::inside(at)) {
                continue;
            }
            building* b = building_get(map_building_at(at));
            building_house* house = b && b->is_valid() ? b->dcast_house() : nullptr;
            if (house && house->house_population() > 0) {
                return true;
            }
        }
    }
    return false;
}

std::vector<tile2i> reference_governor_t::access_roads(const building& b) const {
    std::vector<tile2i> roads;
    const int size = std::max(1, (int)b.size);
    for (int i = -1; i <= size; ++i) {
        for (const tile2i at : {tile2i(b.tile.x() + i, b.tile.y() - 1), tile2i(b.tile.x() + i, b.tile.y() + size),
               tile2i(b.tile.x() - 1, b.tile.y() + i), tile2i(b.tile.x() + size, b.tile.y() + i)}) {
            if (governor_ground_t::inside(at) && governor_ground_t::road(at)
                && std::find(roads.begin(), roads.end(), at) == roads.end()) {
                roads.push_back(at);
            }
        }
    }
    return roads;
}

std::vector<tile2i> reference_governor_t::road_route(const std::vector<tile2i>& starts, int depth,
  std::vector<int16_t>& distance) const {
    distance.assign(GRID_SIZE_TOTAL, -1);
    std::vector<tile2i> order;
    for (const tile2i& start : starts) {
        distance[start.grid_offset()] = 0;
        order.push_back(start);
    }
    for (size_t i = 0; i < order.size(); ++i) {
        const tile2i tile = order[i];
        const int next = distance[tile.grid_offset()] + 1;
        if (next > depth) {
            continue;
        }
        for (const vec2i side : governor_ground_t::SIDES) {
            const tile2i at(tile.x() + side.x, tile.y() + side.y);
            if (governor_ground_t::inside(at) && governor_ground_t::road(at) && distance[at.grid_offset()] < 0) {
                distance[at.grid_offset()] = next;
                order.push_back(at);
            }
        }
    }
    return order;
}

void reference_governor_t::housed_field(std::vector<int16_t>& distance) const {
    std::vector<tile2i> sources;
    for (int y = 0; y < map_grid_height(); ++y) {
        for (int x = 0; x < map_grid_width(); ++x) {
            const tile2i tile(x, y);
            if (governor_ground_t::road(tile) && (housed_road(tile) || _districts.reserved(tile))) {
                sources.push_back(tile);
            }
        }
    }
    road_route(sources, map_grid_width() * 2, distance);
}

bool reference_governor_t::lay_connector(reference_playthrough_t& ref, const std::vector<tile2i>& starts,
  const std::vector<int16_t>& on_roads) {
    const int reach = _rules.workforce.reach;
    std::vector<int16_t> steps(GRID_SIZE_TOTAL, -1);
    std::vector<int> parent(GRID_SIZE_TOTAL, -1);
    std::vector<tile2i> open = starts;
    for (const tile2i& start : starts) {
        steps[start.grid_offset()] = 0;
    }
    tile2i target = tile2i::invalid;
    for (size_t i = 0; i < open.size() && !target.valid(); ++i) {
        const tile2i tile = open[i];
        const int next = steps[tile.grid_offset()] + 1;
        if (next > reach) {
            continue;
        }
        for (const vec2i side : governor_ground_t::SIDES) {
            const tile2i at(tile.x() + side.x, tile.y() + side.y);
            if (!governor_ground_t::inside(at) || steps[at.grid_offset()] >= 0) {
                continue;
            }
            const bool road = governor_ground_t::road(at);
            if (!road && (!governor_ground_t::clear(at) || _districts.reserved(at))) {
                continue;
            }
            steps[at.grid_offset()] = next;
            parent[at.grid_offset()] = tile.grid_offset();
            open.push_back(at);
            const int by_road = on_roads[at.grid_offset()];
            if (road && housed_road(at) && (by_road < 0 || by_road > next + 2)
                && std::find(_failed_links.begin(), _failed_links.end(), at) == _failed_links.end()) {
                target = at;
                break;
            }
        }
    }
    if (!target.valid()) {
        return false;
    }
    std::vector<tile2i> path;
    for (int offset = target.grid_offset(); offset >= 0 && steps[offset] > 0; offset = parent[offset]) {
        const tile2i tile(offset);
        if (!governor_ground_t::road(tile)) {
            path.push_back(tile);
        }
    }
    if (path.empty()) {
        return false;
    }
    const bool laid = ref.lay_road(path);
    if (!laid) {
        _failed_links.push_back(target);
    }
    report(ref, "workforce", "connector %d tiles to %d,%d by_road=%d %s", (int)path.size(), target.x(), target.y(),
      (int)on_roads[target.grid_offset()], laid ? "laid" : "gaps");
    return true;
}

bool reference_governor_t::route_lot(reference_playthrough_t& ref, const std::vector<tile2i>& route, tile2i& placed) {
    if (!affordable(BUILDING_HOUSE_VACANT_LOT, lot_reserve())) {
        return false;
    }
    for (const tile2i& road : route) {
        for (int dy = -1; dy <= 1; ++dy) {
            for (int dx = -1; dx <= 1; ++dx) {
                const tile2i at(road.x() + dx, road.y() + dy);
                if (!governor_ground_t::inside(at) || !governor_ground_t::clear(at) || governor_ground_t::road(at)
                    || _districts.reserved(at) || lost_site(at)) {
                    continue;
                }
                if (ref.place_building_at(BUILDING_HOUSE_VACANT_LOT, at)) {
                    placed = at;
                    report(ref, "workforce", "lot at %d,%d on route", at.x(), at.y());
                    return true;
                }
            }
        }
    }
    return false;
}

void reference_governor_t::check_workforce(reference_playthrough_t& ref) {
    const governor_workforce_rules_t& rules = _rules.workforce;
    if (!rules.unstaffed_days || !rules.reach) {
        return;
    }
    std::vector<unstaffed_t> seen;
    buildings_valid_do([&](building& b) {
        if (!b.is_main() || b.max_workers <= 0 || b.num_workers || b.houses_covered || !b.has_road_access
            || b.is_floodplain_farm() || b.dcast_house()) {
            return;
        }
        const auto known
          = std::find_if(_unstaffed.begin(), _unstaffed.end(), [&](const unstaffed_t& it) { return it.bid == b.id; });
        seen.push_back(known != _unstaffed.end() ? *known : unstaffed_t{b.id, _day, 0, false, {}});
    });
    _unstaffed = seen;
    for (unstaffed_t& lonely : _unstaffed) {
        if (_day - lonely.since < rules.unstaffed_days || ref.built_today()) {
            continue;
        }
        building* b = building_get(lonely.bid);
        const std::vector<tile2i> starts = access_roads(*b);
        if (starts.empty()) {
            continue;
        }
        std::vector<int16_t> on_roads;
        const std::vector<tile2i> route = road_route(starts, rules.reach, on_roads);
        const bool houses = std::any_of(route.begin(), route.end(), [&](tile2i tile) { return housed_road(tile); });
        std::vector<int16_t> all_roads;
        road_route(starts, map_grid_width() * 2, all_roads);
        pcstr kind = houses ? "route_bias" : "no_houses";
        lonely.since = _day + rules.retry_days - rules.unstaffed_days;
        if (lay_connector(ref, starts, all_roads)) {
            report(ref, "workforce", "%s %s at %d,%d action=connector", kind, e_building_type_tokens.name(b->type),
              b->tile.x(), b->tile.y());
            return;
        }
        const int settled = (int)std::count_if(lonely.homes.begin(), lonely.homes.end(), [](tile2i home) {
            building* lot = building_get(map_building_at(home));
            building_house* house = lot && lot->is_valid() ? lot->dcast_house() : nullptr;
            return house && house->house_population() > 0;
        });
        tile2i placed = tile2i::invalid;
        if (settled < rules.route_lots && (int)lonely.homes.size() - settled < 2 && route_lot(ref, route, placed)) {
            lonely.homes.push_back(placed);
            lonely.lots = settled;
            report(ref, "workforce", "%s %s at %d,%d action=lot %d/%d", kind, e_building_type_tokens.name(b->type),
              b->tile.x(), b->tile.y(), lonely.lots, rules.route_lots);
            return;
        }
        if (rules.unreachable && std::find(_unreachable.begin(), _unreachable.end(), b->tile) == _unreachable.end()) {
            _unreachable.push_back(b->tile);
        }
        if (!lonely.reported) {
            lonely.reported = true;
            report(ref, "workforce", "%s %s at %d,%d action=unreachable", kind, e_building_type_tokens.name(b->type),
              b->tile.x(), b->tile.y());
        }
    }
}
