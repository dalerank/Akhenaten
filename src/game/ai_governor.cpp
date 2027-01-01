#include "game/ai_governor.h"

#include "building/building.h"
#include "building/building_house.h"
#include "building/building_house_demands.h"
#include "building/construction/build_planner.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_finance.h"
#include "city/city_kingdome_relations.h"
#include "city/city_labor.h"
#include "city/city_population.h"
#include "city/city_religion.h"
#include "city/city_resource.h"
#include "city/city_sentiment.h"
#include "city/city_taxes.h"
#include "city/city_trade.h"
#include "core/app_module.h"
#include "core/calc.h"
#include "core/eventbus.h"
#include "core/frame_hooks.h"
#include "core/log.h"
#include "core/xvalue.h"
#include "das/das_vm.h"
#include "empire/empire.h"
#include "figure/formation.h"
#include "game/ai_governor_chunks.h"
#include "game/game_events.h"
#include "game/governor_fishery.h"
#include "game/governor_income.h"
#include "game/governor_journal.h"
#include "game/mission.h"
#include "game/simulation.h"
#include "game/simulation_time.h"
#include "grid/grid.h"
#include "grid/road_access.h"
#include "grid/road_network.h"
#include "grid/routing/routing.h"
#include "grid/terrain.h"
#include "io/chunk_serializer.h"
#include "core/script_native.h"
#include "scenario/invasion_auto_resolve.h"
#include "scenario/request.h"
#include "scenario/scenario.h"

#include <algorithm>
#include <cstdlib>
#include <vector>

ai_governor_settings_t DAS_CONFIG_TABLE(ai_governor_defaults);

ai_governor_t& ai_governor() {
    return xvalue<ai_governor_t>::ref();
}

class ai_governor_system : public sim_system {
public:
    const char* name() const override { return "ai_governor"; }
    void on_reset() override { ai_governor().reset(); }
    void push_save_sections() override { g_chunk_io.push_chunk<ai_governor_chunk>(ai_governor_chunk::size, false); }
};

void ANK_REGISTER_APPLICATION_MODULE(register_ai_governor_system) {
    static ai_governor_system system;
    g_simulation.register_system(&system);
    frame_events().on_sim_tick.add([] { ai_governor().after_tick(); });
}

void ai_governor_t::reset() {
    governor_journal().close(governor_journal_t::e_owner_city);
    _active = false;
    _settings_pending = true;
    _last_day = -1;
    _next_house = 0;
    _next_farm_day = 0;
    _next_mine_day = 0;
    _next_wharf_day = 0;
    _hire_until_day = 0;
    _failed_sites.clear();
    _defending = false;
    _reported_no_army = false;
    _next_finance_day = 0;
    _next_trade_day = 0;
    _next_route_day = 0;
    _next_square_day = 0;
    _next_temple_day = 0;
    _next_health_day = 0;
    _fresh_healers.clear();
    _next_request_day = 0;
    _requests.reset();
}

void ai_governor_t::load_settings() {
    _settings = ai_governor_defaults;
    if (_settings.target_population <= 0 && scenario().win_criteria.population.enabled) {
        _settings.target_population = scenario().win_criteria.population.goal;
    }
    _settings_pending = false;
}

ai_governor_settings_t& ai_governor_t::settings() {
    if (_settings_pending) {
        load_settings();
    }
    return _settings;
}

void ai_governor_t::loaded(bool active, bool has_jobs, bool has_outposts) {
    _active = active;
    const ai_governor_settings_t saved = _settings;
    load_settings();
    _next_square_day = 0;
    _next_temple_day = 0;
    _next_health_day = 0;
    _fresh_healers.clear();
    _next_request_day = 0;
    if (has_jobs) {
        const ai_governor_settings_t fresh = _settings;
        _settings = saved;
        _settings.care = fresh.care;
        _settings.needs = fresh.needs;
        _settings.food_farms = fresh.food_farms;
        _settings.mines = fresh.mines;
        if (!has_outposts) {
            _settings.mine_gold = fresh.mine_gold;
            _settings.catch_fish = fresh.catch_fish;
            _settings.mine_funds = fresh.mine_funds;
            _settings.mine_people = fresh.mine_people;
            _settings.mine_days = fresh.mine_days;
            _settings.palace_radius = fresh.palace_radius;
            _settings.fish_months = fresh.fish_months;
            _settings.fish_days = fresh.fish_days;
            _settings.wharf_catch = fresh.wharf_catch;
            _settings.wharves_per_point = fresh.wharves_per_point;
            _settings.boat_range = fresh.boat_range;
            _settings.spare_workers = fresh.spare_workers;
            _settings.outpost_road = fresh.outpost_road;
            _settings.outpost_lots = fresh.outpost_lots;
            _settings.outpost_radius = fresh.outpost_radius;
        }
        return;
    }
    _settings.clear_ruins = saved.clear_ruins;
    _settings.cover_fire = saved.cover_fire;
    _settings.cover_collapse = saved.cover_collapse;
    _settings.build_housing = saved.build_housing;
    _settings.target_population = saved.target_population;
    _settings.min_funds = saved.min_funds;
    _settings.fire_risk = saved.fire_risk;
    _settings.collapse_risk = saved.collapse_risk;
    _settings.cover_radius = saved.cover_radius;
    _settings.place_radius = saved.place_radius;
    _settings.housing_room = saved.housing_room;
    _settings.lots_per_day = saved.lots_per_day;
    _settings.ruins_per_day = saved.ruins_per_day;
    _settings.sites_per_day = saved.sites_per_day;
    _next_farm_day = 0;
    _defending = false;
    _next_finance_day = 0;
    _next_trade_day = 0;
    _next_route_day = 0;
}

void ai_governor_t::set_active(bool active) {
    settings();
    if (_active == active) {
        return;
    }
    _active = active;
    if (!active) {
        _requests.release();
        governor_journal().close(governor_journal_t::e_owner_city);
    }
    report("%s", active ? "on" : "off");
}

template <typename... Args>
void ai_governor_t::report(pcstr fmt, const Args&... args) const {
    bstring256 what;
    what.printf(fmt, args...);
    logs::info("[ai_governor] %s y=%d m=%d d=%d", what.c_str(), simtime().year, simtime().month, simtime().day);
}

bool ai_governor_t::saving_funds() const {
    return _settings.hold_funds && city_finance().treasury() < _settings.target_funds;
}

bool ai_governor_t::can_spend(bool urgent) const {
    return city_finance().treasury() > _settings.min_funds && (urgent || !saving_funds());
}

bool ai_governor_t::enter_build_mode(e_building_type type) {
    events::emit(event_city_building_mode{type});
    events::process();
    return city_planner().build_type == type;
}

tile2i ai_governor_t::cursor_for(tile2i corner, int size) {
    const int last = std::max(1, size) - 1;
    switch (map_view_orientation()) {
    case DIR_2_BOTTOM_RIGHT:
        return tile2i(corner.x() + last, corner.y());
    case DIR_4_BOTTOM_LEFT:
        return tile2i(corner.x() + last, corner.y() + last);
    case DIR_6_TOP_LEFT:
        return tile2i(corner.x(), corner.y() + last);
    default:
        return corner;
    }
}

bool ai_governor_t::place_at(e_building_type type, tile2i tile) {
    build_planner& planner = city_planner();
    const tile2i cursor = cursor_for(tile, building_static_params::get(type).building_size);
    planner.update(cursor);
    if (planner.can_be_placed() != CAN_PLACE) {
        return false;
    }
    const int before = city_building_stats().count_total(type);
    planner.construction_start(cursor);
    planner.construction_update(cursor);
    planner.construction_finalize();
    planner.validate_last_created();
    return city_building_stats().count_total(type) > before;
}

tile2i ai_governor_t::place_near(e_building_type type, tile2i center, int radius, int gap) {
    const int size = std::max(1, (int)building_static_params::get(type).building_size);
    journal_search_t search{type, center, radius};
    for (int ring = 0; ring <= radius; ++ring) {
        for (int dy = -ring; dy <= ring; ++dy) {
            for (int dx = -ring; dx <= ring; ++dx) {
                if (std::max(std::abs(dx), std::abs(dy)) != ring) {
                    continue;
                }
                const tile2i tile(center.x() + dx, center.y() + dy);
                if (!map_grid_is_inside(tile, vec2i{size, size})) {
                    ++search.off_map;
                    continue;
                }
                if (!map_has_road_access(tile, size)) {
                    ++search.no_road;
                    continue;
                }
                if (gap && covered(tile, type, gap - 1)) {
                    ++search.kept_free;
                    continue;
                }
                ++search.tried;
                if (place_at(type, tile)) {
                    search.placed = tile;
                    governor_journal().searched(search);
                    return tile;
                }
            }
        }
    }
    governor_journal().searched(search);
    return tile2i::invalid;
}

bool ai_governor_t::covered(tile2i tile, e_building_type type) const {
    return covered(tile, type, _settings.cover_radius);
}

bool ai_governor_t::covered(tile2i tile, e_building_type type, int radius) const {
    bool found = false;
    buildings_valid_do(
      [&](building& b) {
          if (calc_maximum_distance(b.tile, tile) <= radius) {
              found = true;
          }
      },
      type);
    return found;
}

void ai_governor_t::use_tool(tile2i tile) {
    build_planner& planner = city_planner();
    planner.update(tile);
    planner.construction_start(tile);
    planner.construction_update(tile);
    planner.construction_finalize();
}

void ai_governor_t::clear_ruins() {
    if (!_settings.clear_ruins || !can_spend(false)) {
        return;
    }
    governor_journal_t::scope_t scope(e_journal_rule_ruins);
    int cleared = 0;
    for (int y = 0; y < map_grid_height() && cleared < _settings.ruins_per_day; ++y) {
        for (int x = 0; x < map_grid_width() && cleared < _settings.ruins_per_day; ++x) {
            const tile2i tile(x, y);
            if (!map_terrain_is(tile, TERRAIN_RUBBLE) || !can_spend(false)) {
                continue;
            }
            if (!enter_build_mode(BUILDING_CLEAR_LAND)) {
                return;
            }
            use_tool(tile);
            if (!map_terrain_is(tile, TERRAIN_RUBBLE)) {
                ++cleared;
                governor_journal().placed(BUILDING_CLEAR_LAND, tile, true);
                report("cleared ruin at %d,%d", x, y);
            }
        }
    }
}

void ai_governor_t::cover_risks(bool fire) {
    if (!(fire ? _settings.cover_fire : _settings.cover_collapse)) {
        return;
    }
    const e_building_type cover = fire ? BUILDING_FIREHOUSE : BUILDING_ARCHITECT_POST;
    const int threshold = fire ? _settings.fire_risk : _settings.collapse_risk;
    svector<tile2i, 16> sites;
    buildings_valid_do([&](building& b) {
        const bool proof = fire ? b.fire_proof : b.damage_proof;
        if (!b.is_main() || proof || b.type == cover || b.type == BUILDING_BURNING_RUIN
            || sites.size() >= sites.capacity()) {
            return;
        }
        const int risk = fire ? b.fire_risk : b.collapse_risk;
        if (risk < threshold || covered(b.tile, cover)) {
            return;
        }
        for (const tile2i& site : sites) {
            if (calc_maximum_distance(site, b.tile) <= _settings.cover_radius) {
                return;
            }
        }
        sites.push_back(b.tile);
    });

    int tries = 0;
    for (const tile2i& site : sites) {
        if (tries++ >= _settings.sites_per_day || !can_spend(true) || covered(site, cover)) {
            continue;
        }
        if (!enter_build_mode(cover)) {
            return;
        }
        governor_journal_t::scope_t scope(e_journal_rule_damage, cover,
          {{"fire", fire}, {"x", site.x()}, {"y", site.y()}});
        const tile2i placed = place_near(cover, site, _settings.place_radius);
        pcstr what = e_building_type_tokens.name(cover);
        if (placed.valid()) {
            report("placed %s at %d,%d for %d,%d", what, placed.x(), placed.y(), site.x(), site.y());
        } else {
            report("no site for %s near %d,%d", what, site.x(), site.y());
        }
    }
}

void ai_governor_t::build_housing() {
    if (!_settings.build_housing || _settings.target_population <= 0) {
        return;
    }
    const auto& population = city_population();
    const auto& labor = city_labor();
    if (labor.unemployment_percentage > _settings.max_unemployment) {
        return;
    }
    const int jobs = labor.workers_employed + labor.workers_needed;
    const bool short_of_workers
      = labor.workers_needed > 0 && labor.workers_needed * 100 >= _settings.labor_shortage * jobs;
    if ((population.current >= _settings.target_population && !short_of_workers)
        || population.room_in_houses >= _settings.housing_room) {
        return;
    }

    std::vector<tile2i> houses;
    buildings_valid_do([&](building& b) {
        if (b.is_house() && b.is_main()) {
            houses.push_back(b.tile);
        }
    });
    if (houses.empty() || !enter_build_mode(BUILDING_HOUSE_VACANT_LOT)) {
        return;
    }
    governor_journal_t::scope_t scope(e_journal_rule_housing, BUILDING_HOUSE_VACANT_LOT,
      {{"pop", population.current}, {"target", _settings.target_population}, {"room", population.room_in_houses},
        {"unemployment", labor.unemployment_percentage}});

    const bool hiring = simtime().absolute_day(true) < _hire_until_day;
    int placed = 0;
    for (size_t i = 0; i < houses.size() && placed < _settings.lots_per_day && can_spend(hiring); ++i) {
        const tile2i center = houses[(_next_house + i) % houses.size()];
        const tile2i tile = place_near(BUILDING_HOUSE_VACANT_LOT, center, 2);
        if (tile.valid()) {
            ++placed;
            report("placed house lot at %d,%d pop=%d/%d room=%d", tile.x(), tile.y(), population.current,
              _settings.target_population, population.room_in_houses);
        }
    }
    _next_house = (_next_house + 1) % std::max<int>(1, static_cast<int>(houses.size()));
}

bool ai_governor_t::job_enabled(const xstring& job) const {
    const auto value = archive_helper::get(_settings, job, true);
    return value && archive_helper::bvariant_to_number(*value) != 0.0;
}

bool ai_governor_t::house_lacks(const house_demands_missing& missing, const xstring& need) const {
    const auto value = archive_helper::get(missing, need, true);
    return value && archive_helper::bvariant_to_number(*value) > 0.0;
}

e_building_type ai_governor_t::pick_service(const ai_governor_need_t& need, tile2i tile) const {
    e_building_type pick = BUILDING_NONE;
    for (const e_building_type type : need.buildings) {
        if (covered(tile, type, need.radius)) {
            if (need.any_serves) {
                return BUILDING_NONE;
            }
            continue;
        }
        if (pick == BUILDING_NONE && scenario().building_allowed(type) && !failed_near(type, tile, need.radius)) {
            pick = type;
        }
    }
    if (pick != BUILDING_NONE && need.supplier != BUILDING_NONE && scenario().building_allowed(need.supplier)
        && city_building_stats().count_total(need.supplier) == 0 && !failed_near(need.supplier, tile, need.radius)) {
        return need.supplier;
    }
    return pick;
}

void ai_governor_t::add_need_site(std::vector<need_site_t>& sites, const need_site_t& site) const {
    for (const need_site_t& other : sites) {
        if (other.type == site.type && calc_maximum_distance(other.tile, site.tile) <= site.radius) {
            return;
        }
    }
    sites.push_back(site);
}

void ai_governor_t::note_house_needs(building_house& house, std::vector<need_site_t>& sites) const {
    const int level = house.house_level();
    const bool top = house.type() >= BUILDING_HOUSE_PALATIAL_ESTATE;
    house_demands current = {};
    house_demands next = {};
    const bool keeps = house.has_required_goods_and_services(0, &current) == e_house_evolve;
    if (keeps && !top) {
        house.has_required_goods_and_services(1, &next);
    }
    house_demands& lacking = keeps ? next : current;
    const int food_types = building_house::get_model(keeps && !top ? level + 1 : level).food_types;
    if (food_types > 0 && house.runtime_data().bazaar_access == 0) {
        ++lacking.missing.food;
    }

    const tile2i tile = house.base.tile;
    for (int order = 0; order < (int)_settings.needs.size(); ++order) {
        const ai_governor_need_t& need = _settings.needs[order];
        if (!job_enabled(need.job) || !house_lacks(lacking.missing, need.need)) {
            continue;
        }
        const e_building_type type = pick_service(need, tile);
        if (type != BUILDING_NONE) {
            add_need_site(sites, {type, tile, need.urgent, order, need.radius});
        }
    }
}

void ai_governor_t::note_tax_need(building_house& house, std::vector<need_site_t>& sites) const {
    const tile2i tile = house.base.tile;
    if (house.runtime_data().tax_coverage > 0 || covered(tile, BUILDING_TAX_COLLECTOR, _settings.tax_radius)
        || failed_near(BUILDING_TAX_COLLECTOR, tile, _settings.tax_radius)) {
        return;
    }
    add_need_site(sites, {BUILDING_TAX_COLLECTOR, tile, false, (int)_settings.needs.size(), _settings.tax_radius});
}

void ai_governor_t::serve_needs() {
    const int day = simtime().absolute_day(true);
    _failed_sites.erase(std::remove_if(_failed_sites.begin(), _failed_sites.end(),
                          [day](const failed_site_t& failed) { return failed.until_day <= day; }),
      _failed_sites.end());
    std::vector<need_site_t> sites;
    const bool taxes = _settings.collect_taxes && city_building_stats().has_palace();
    buildings_house_do([&](building_house* house) {
        if (!house->base.is_main() || house->house_population() <= 0) {
            return;
        }
        note_house_needs(*house, sites);
        if (taxes) {
            note_tax_need(*house, sites);
        }
    });
    std::stable_sort(sites.begin(), sites.end(),
      [](const need_site_t& a, const need_site_t& b) { return a.urgent != b.urgent ? a.urgent : a.order < b.order; });

    int placed = 0;
    for (const need_site_t& site : sites) {
        if (
          placed >= _settings.needs_per_day || !can_spend(site.urgent) || covered(site.tile, site.type, site.radius)) {
            continue;
        }
        if (!enter_build_mode(site.type)) {
            continue;
        }
        ++placed;
        governor_journal_t::scope_t scope(e_journal_rule_services, site.type,
          {{"x", site.tile.x()}, {"y", site.tile.y()}, {"urgent", site.urgent}, {"order", site.order}});
        const tile2i tile = place_near(site.type, site.tile, std::min(_settings.place_radius, site.radius));
        pcstr what = e_building_type_tokens.name(site.type);
        if (tile.valid()) {
            report("placed %s at %d,%d for house at %d,%d", what, tile.x(), tile.y(), site.tile.x(), site.tile.y());
        } else {
            _failed_sites.push_back({site.type, site.tile, day + _settings.retry_days});
            report("no site for %s near house at %d,%d", what, site.tile.x(), site.tile.y());
        }
    }
}

bool ai_governor_t::failed_near(e_building_type type, tile2i tile, int radius) const {
    for (const failed_site_t& failed : _failed_sites) {
        if (failed.type == type && calc_maximum_distance(failed.tile, tile) <= radius) {
            return true;
        }
    }
    return false;
}

void ai_governor_t::grow_food() {
    const int day = simtime().absolute_day(true);
    const auto& resources = city_resource();
    if (!_settings.serve_food || day < _next_farm_day || scenario().kingdom_supplies_grain
        || resources.food_needed_per_month <= 0 || resources.food_supply_months >= _settings.food_months
        || !can_spend(true)) {
        return;
    }

    tile2i center = tile2i::invalid;
    buildings_valid_do(
      [&](building& b) {
          if (!center.valid()) {
              center = b.tile;
          }
      },
      BUILDING_GRANARY);
    if (!center.valid()) {
        return;
    }

    for (const e_building_type farm : _settings.food_farms) {
        const e_resource food = building_static_params::get(farm).output.resource;
        if (!resources.is_food_allowed(food) || !enter_build_mode(farm)) {
            continue;
        }
        _next_farm_day = day + _settings.farm_days;
        governor_journal_t::scope_t scope(e_journal_rule_food, farm,
          {{"food_months", resources.food_supply_months}, {"target_months", _settings.food_months}});
        const tile2i tile = place_near(farm, center, _settings.farm_radius);
        pcstr what = e_building_type_tokens.name(farm);
        if (tile.valid()) {
            report("placed %s at %d,%d food months=%d", what, tile.x(), tile.y(), resources.food_supply_months);
            return;
        }
        report("no farmland for %s near granary at %d,%d", what, center.x(), center.y());
    }
}

bool ai_governor_t::find_workers(e_building_type type, int days) {
    const auto& labor = city_labor();
    if (labor.unemployment_percentage >= _settings.spare_workers
        && labor.workers_unemployed >= building_static_params::get(type).laborers) {
        return true;
    }
    _hire_until_day = simtime().absolute_day(true) + days;
    governor_journal().outcome(e_journal_outcome_no_labour);
    return false;
}

bool ai_governor_t::can_afford(e_building_type type, int road, int reserve) const {
    const int cost = building_static_params::get(type).get_cost()
                     + road * building_static_params::get(BUILDING_ROAD).get_cost() + reserve;
    return city_finance().treasury() - cost >= _settings.min_funds;
}

void ai_governor_t::chart(governor_ground_t& ground, tile2i hub, tile2i corner, int size) {
    const int network = map_road_network_get(hub);
    ground.survey(hub);
    ground.spread([&](tile2i at) {
        const bool footprint
          = at.x() >= corner.x() && at.y() >= corner.y() && at.x() < corner.x() + size && at.y() < corner.y() + size;
        return footprint || (governor_ground_t::road(at) && map_road_network_get(at) != network);
    });
}

int ai_governor_t::outpost_road(const governor_ground_t& ground, e_building_type type, tile2i tile) {
    const int size = building_static_params::get(type).building_size;
    tile2i from = tile2i::invalid;
    const int road = ground.link(tile, size, from);
    if (road < 0 || road > _settings.outpost_road || !can_afford(type, road)
        || (city_planner().build_type != type && !enter_build_mode(type))) {
        return governor_fishery_t::NO_ROAD;
    }
    city_planner().update(cursor_for(tile, size));
    return city_planner().can_be_placed() == CAN_PLACE ? road : governor_fishery_t::NO_ROAD;
}

bool ai_governor_t::build_outpost(e_building_type type, tile2i tile, tile2i hub) {
    const int size = building_static_params::get(type).building_size;
    governor_ground_t ground;
    chart(ground, hub, tile, size);
    tile2i from = tile2i::invalid;
    const int road = ground.link(tile, size, from);
    const bool built = road >= 0 && enter_build_mode(type) && place_at(type, tile);
    governor_journal().placed(type, tile, built);
    report("%s %s at %d,%d, road of %d tiles", built ? "placed" : "refused", e_building_type_tokens.name(type),
      tile.x(), tile.y(), road);
    if (built && road > 0 && enter_build_mode(BUILDING_ROAD)) {
        for (const tile2i& step : ground.path(from)) {
            use_tool(step);
        }
    }
    return built;
}

bool ai_governor_t::settle_outposts(const svector<e_building_type, 8>& types) {
    const auto houses_near = [&](tile2i tile) {
        int houses = 0;
        buildings_valid_do([&](building& b) {
            houses += b.is_house() && b.is_main() && calc_maximum_distance(b.tile, tile) <= _settings.outpost_radius;
        });
        return houses;
    };
    tile2i outpost = tile2i::invalid;
    int lots = 0;
    for (const e_building_type type : types) {
        buildings_valid_do(
          [&](building& b) {
              if (lots <= 0 && b.is_main() && !b.num_workers && b.houses_covered <= 0) {
                  outpost = b.tile;
                  lots = _settings.outpost_lots - houses_near(b.tile);
              }
          },
          type);
    }
    if (lots <= 0 || !enter_build_mode(BUILDING_HOUSE_VACANT_LOT)) {
        return false;
    }
    governor_journal_t::scope_t scope(e_journal_rule_housing, BUILDING_HOUSE_VACANT_LOT,
      {{"x", outpost.x()}, {"y", outpost.y()}, {"lots", lots}});
    int placed = 0;
    while (placed < lots && can_spend(true)
           && place_near(BUILDING_HOUSE_VACANT_LOT, outpost, _settings.outpost_radius).valid()) {
        ++placed;
    }
    report("placed %d house lots for the workers at %d,%d", placed, outpost.x(), outpost.y());
    return placed > 0;
}

void ai_governor_t::catch_fish() {
    const int day = simtime().absolute_day(true);
    if (!_settings.catch_fish || day < _next_wharf_day || !can_spend(true)) {
        return;
    }
    _next_wharf_day = day + _settings.fish_days;
    tile2i granary = tile2i::invalid;
    tile2i hub = tile2i::invalid;
    buildings_valid_do(
      [&](building& b) {
          if (!hub.valid() && b.is_main() && b.has_road_access) {
              granary = b.tile;
              hub = b.road_access;
          }
      },
      BUILDING_GRANARY);
    const governor_fishery_t fishery(
      {_settings.fish_months, _settings.wharf_catch, _settings.wharves_per_point, _settings.boat_range});
    if (!hub.valid() || settle_outposts({BUILDING_FISHING_WHARF, BUILDING_SHIPWRIGHT}) || !fishery.wanted()) {
        return;
    }
    governor_journal_t::scope_t scope(e_journal_rule_food, BUILDING_FISHING_WHARF,
      {{"food_months", city_resource().food_supply_months}, {"target_months", _settings.fish_months},
        {"wharves_wanted", fishery.wharves_wanted()}});
    if (!can_afford(BUILDING_FISHING_WHARF, 0)) {
        governor_journal().outcome(e_journal_outcome_no_funds);
        return;
    }
    governor_ground_t ground;
    chart(ground, hub);
    const governor_fishery_t::site_t next
      = fishery.next_site(granary, [&](e_building_type type, tile2i tile) { return outpost_road(ground, type, tile); });
    if (!next.tile.valid()) {
        report("no shore for %s within reach of the granary at %d,%d", e_building_type_tokens.name(next.type),
          granary.x(), granary.y());
        governor_journal().outcome(e_journal_outcome_no_site);
        return;
    }
    if (find_workers(next.type, _settings.fish_days) && build_outpost(next.type, next.tile, hub)) {
        _next_wharf_day = day + 1;
    }
}

bool ai_governor_t::house_gold(tile2i homes) {
    for (const e_building_type mine : _settings.mines) {
        const e_building_type palace = governor_income_t::missing_palace(mine);
        tile2i gold = tile2i::invalid;
        buildings_valid_do([&](building& b) { gold = !gold.valid() && b.is_main() ? b.tile : gold; }, mine);
        if (!gold.valid() || palace == BUILDING_NONE || !can_afford(palace, 0) || !enter_build_mode(palace)) {
            continue;
        }
        governor_journal_t::scope_t scope(e_journal_rule_income, palace, {{"x", gold.x()}, {"y", gold.y()}});
        tile2i tile = place_near(palace, gold, _settings.palace_radius);
        if (!tile.valid()) {
            tile = place_near(palace, homes, _settings.palace_radius);
        }
        report("%s %s for the gold of %d,%d", tile.valid() ? "placed" : "no site for",
          e_building_type_tokens.name(palace), gold.x(), gold.y());
        return tile.valid();
    }
    return false;
}

void ai_governor_t::mine_gold() {
    const int day = simtime().absolute_day(true);
    if (!_settings.mine_gold || day < _next_mine_day || !can_spend(true)) {
        return;
    }
    _next_mine_day = day + _settings.mine_days;
    const governor_income_rules_t rules{
      _settings.mine_funds, _settings.mine_people, _settings.mine_days, _settings.palace_radius, _settings.mines};
    const governor_income_t income(rules);
    const tile2i homes = governor_care_t::housing_center();
    if (!homes.valid()) {
        return;
    }
    if (house_gold(homes)) {
        _next_mine_day = day + 1;
        return;
    }
    const building* palace = building_get(city_building_stats().get_palace_id());
    const bool has_palace = city_building_stats().has_palace();
    svector<e_building_type, 8> workplaces = _settings.mines;
    if (has_palace) {
        workplaces.push_back(palace->type);
    }
    if (settle_outposts(workplaces) || !income.wanted()) {
        return;
    }
    const tile2i hub
      = has_palace ? palace->road_access : map_closest_road_within_radius(homes, 1, _settings.palace_radius);
    if (!hub.valid()) {
        return;
    }
    governor_ground_t ground;
    chart(ground, hub);
    for (const e_building_type mine : _settings.mines) {
        const e_building_type missing = governor_income_t::missing_palace(mine);
        const bool paid = missing != BUILDING_NONE || (has_palace && palace->num_workers > 0);
        if (!paid || !scenario().building_allowed(mine) || !enter_build_mode(mine)) {
            continue;
        }
        governor_journal_t::scope_t scope(e_journal_rule_income, mine,
          {{"funds", city_finance().treasury()}, {"target_funds", _settings.mine_funds},
            {"unemployment", city_labor().unemployment_percentage}});
        const int palace_cost = missing != BUILDING_NONE ? building_static_params::get(missing).get_cost() : 0;
        if (!can_afford(mine, 0, palace_cost)) {
            governor_journal().outcome(e_journal_outcome_no_funds);
            continue;
        }
        const tile2i site
          = income.site(mine, homes, [&](tile2i tile) { return outpost_road(ground, mine, tile) >= 0; });
        if (site.valid()) {
            if (find_workers(mine, _settings.mine_days) && build_outpost(mine, site, hub)) {
                _next_mine_day = day + 1;
            }
            return;
        }
        const tile2i ore = income.site(mine, homes);
        tile2i from = tile2i::invalid;
        const bool cut_off = ore.valid() && ground.link(ore, building_static_params::get(mine).building_size, from) < 0;
        report("no site for %s: %s", e_building_type_tokens.name(mine),
          cut_off       ? "the ore is across the water"
          : ore.valid() ? "the ore is too far"
                        : "no free ore");
        governor_journal().outcome(cut_off ? e_journal_outcome_no_road : e_journal_outcome_no_site);
    }
}

void ai_governor_t::defend() {
    if (!_settings.defend_city) {
        return;
    }
    std::vector<formation*> enemies;
    std::vector<formation*> companies;
    formations().foreach ([&](formation* m) {
        if (m->num_figures <= 0 || m->is_herd) {
            return;
        }
        if (!m->own_batalion) {
            if (!invasion_auto_resolve().is_formation_frozen(m)) {
                enemies.push_back(m);
            }
            return;
        }
        if (!m->in_distant_battle && m->request_event_id < 0 && !m->cursed_by_seth) {
            companies.push_back(m);
        }
    });

    if (enemies.empty()) {
        _reported_no_army = false;
        if (!_defending) {
            return;
        }
        _defending = false;
        for (formation* m : companies) {
            if (!m->is_at_fort && m->standard_tile != m->home) {
                events::emit(event_player_formation_return_home{m->id});
                report("company %d back to fort at %d,%d", m->batalion_id, m->home.x(), m->home.y());
                governor_journal().act(e_journal_rule_defend, "recall", {{"company", m->batalion_id}});
            }
        }
        return;
    }

    if (companies.empty()) {
        if (!_reported_no_army) {
            _reported_no_army = true;
            report("%d enemy formations in the city, no companies to send", (int)enemies.size());
        }
        return;
    }

    const bool engaged = _defending;
    _defending = true;
    bool any_target = false;
    for (formation* m : companies) {
        routing().calculate_distances(m->home);
        formation* target = nullptr;
        int best = 0;
        for (formation* enemy : enemies) {
            if (routing().distance(enemy->tile) <= 0 || invasion_auto_resolve_target_blocked(enemy->tile)) {
                continue;
            }
            const int distance = calc_maximum_distance(m->tile, enemy->tile);
            if (!target || distance < best) {
                target = enemy;
                best = distance;
            }
        }
        if (!target) {
            continue;
        }
        any_target = true;
        if (engaged && calc_maximum_distance(m->standard_tile, target->tile) <= _settings.retarget_distance) {
            continue;
        }
        events::emit(event_player_formation_move_to{m->id, target->tile});
        report("company %d sent at enemy formation %d at %d,%d", m->batalion_id, target->id, target->tile.x(),
          target->tile.y());
        governor_journal().act(e_journal_rule_defend, "send",
          {{"company", m->batalion_id}, {"x", target->tile.x()}, {"y", target->tile.y()}, {"distance", best}});
    }
    if (!any_target && !_reported_no_army) {
        _reported_no_army = true;
        report("%d enemy formations in the city, none reachable", (int)enemies.size());
    }
}

bool ai_governor_t::relieve_people() {
    const governor_care_t care(_settings.care);
    const int tax = care.tax_relief();
    const int wages = tax ? 0 : care.wage_relief();
    if (!tax && !wages) {
        return false;
    }
    if (tax) {
        events::emit(event_finance_change_tax{-tax});
    } else {
        events::emit(event_finance_change_wages{wages});
    }
    report("mood %d, %d workers missing, %d empty houses: tax %d%% -> %d%%, wages %d -> %d", city_sentiment().value,
      city_labor().workers_needed, governor_care_t::empty_houses(), (int)city_taxes().tax_percentage,
      (int)city_taxes().tax_percentage - tax, (int)city_finance().wages, (int)city_finance().wages + wages);
    governor_journal().act(tax ? e_journal_rule_tax : e_journal_rule_wages, tax ? "relieve_tax" : "relieve_wages",
      {{"mood", city_sentiment().value}, {"unfilled", city_labor().workers_needed},
        {"empty_houses", governor_care_t::empty_houses()}, {"tax", (int)city_taxes().tax_percentage},
        {"tax_change", -tax}, {"wages", (int)city_finance().wages}, {"wages_change", wages}});
    return true;
}

void ai_governor_t::hold_festivals() {
    if (!_settings.serve_religion) {
        return;
    }
    const governor_care_t care(_settings.care);
    const e_god god = care.festival_god();
    if (god != GOD_UNKNOWN) {
        care.hold_festival(god);
        report("festival for %s, god mood %d, city mood %d", e_god_tokens.name(god), (int)city_gods().gods[god].mood,
          city_sentiment().value);
        governor_journal().act(e_journal_rule_festival, "festival",
          {{"god", e_god_tokens.name(god), "GOD_"}, {"god_mood", (int)city_gods().gods[god].mood},
            {"mood", city_sentiment().value}});
    }
}

void ai_governor_t::please_gods() {
    if (!_settings.serve_religion || !can_spend(true)) {
        return;
    }
    const int day = simtime().absolute_day(true);
    const governor_care_t care(_settings.care);
    if (day >= _next_square_day && care.wants_square()) {
        governor_journal_t::scope_t scope(e_journal_rule_square, BUILDING_FESTIVAL_SQUARE);
        _next_square_day = day + _settings.care.retry_days;
        tile2i corner;
        if (care.find_square([](tile2i) { return false; }, corner)) {
            const bool built = care.build_square(corner);
            governor_journal().placed(BUILDING_FESTIVAL_SQUARE, corner, built);
            report("festival square %s at %d,%d", built ? "placed" : "refused", corner.x(), corner.y());
        } else {
            report("no site for a festival square");
            governor_journal().outcome(e_journal_outcome_no_site);
        }
        return;
    }
    const e_god god = day >= _next_temple_day ? care.neglected_god() : GOD_UNKNOWN;
    if (god == GOD_UNKNOWN) {
        return;
    }
    _next_temple_day = day + _settings.care.retry_days;
    const e_building_type temple = city_gods().gods[god].static_params().temple_type;
    if (!enter_build_mode(temple)) {
        return;
    }
    governor_journal_t::scope_t scope(e_journal_rule_gods, temple,
      {{"god", e_god_tokens.name(god), "GOD_"}, {"god_mood", (int)city_gods().gods[god].mood},
        {"coverage", city_gods().coverage_avg(god)}});
    const tile2i tile = place_near(temple, governor_care_t::housing_center(), _settings.care.square_radius);
    report("%s %s, god mood %d, coverage %d", tile.valid() ? "placed" : "no site for",
      e_building_type_tokens.name(temple), (int)city_gods().gods[god].mood, city_gods().coverage_avg(god));
}

void ai_governor_t::heal_houses() {
    const int day = simtime().absolute_day(true);
    if (!_settings.serve_health || day < _next_health_day || !can_spend(true)) {
        return;
    }
    const governor_care_t care(_settings.care);
    care.forget_started(_fresh_healers, day);
    const governor_care_t::sick_house_t danger = care.malaria_danger(_fresh_healers, day);
    if (danger.healer != BUILDING_NONE && enter_build_mode(danger.healer)) {
        governor_journal_t::scope_t scope(e_journal_rule_health, danger.healer, {{"people", danger.risk}});
        const tile2i tile = place_near(danger.healer, danger.tile, _settings.care.malaria_reach,
          std::min(_settings.care.service_gap, _settings.care.malaria_reach));
        _next_health_day = day + (tile.valid() ? _settings.care.health_days : _settings.care.retry_days);
        report("%s %s for %d people in malaria danger near %d,%d", tile.valid() ? "placed" : "no site for",
          e_building_type_tokens.name(danger.healer), danger.risk, danger.tile.x(), danger.tile.y());
        if (tile.valid()) {
            _fresh_healers.push_back({danger.tile, day});
            return;
        }
    }
    const governor_care_t::sick_house_t sick = care.sick_house(_fresh_healers);
    if (sick.healer == BUILDING_NONE || !enter_build_mode(sick.healer)) {
        return;
    }
    governor_journal_t::scope_t scope(e_journal_rule_health, sick.healer, {{"risk", sick.risk}});
    const tile2i tile = place_near(sick.healer, sick.tile, _settings.care.health_radius, _settings.care.service_gap);
    if (tile.valid() && _settings.care.service_gap) {
        _fresh_healers.push_back({tile, day, sick.healer});
    }
    _next_health_day = day + (tile.valid() ? _settings.care.health_days : _settings.care.retry_days);
    report("%s %s for house at %d,%d, sickness risk %d", tile.valid() ? "placed" : "no site for",
      e_building_type_tokens.name(sick.healer), sick.tile.x(), sick.tile.y(), sick.risk);
}

void ai_governor_t::answer_requests() {
    if (!_settings.manage_trade) {
        _requests.release();
        return;
    }
    const e_resource sent = _requests.answer(_settings.care);
    if (sent != RESOURCE_NONE) {
        report("sent %s to Pharaoh, kingdom rating %d", resource_name(sent).c_str(), (int)city_kingdome().rating);
        governor_journal().act(e_journal_rule_requests, "send",
          {{"resource", resource_name(sent).c_str()}, {"kingdom", (int)city_kingdome().rating}});
    }
    const int day = simtime().absolute_day(true);
    if (day < _next_request_day || !can_spend(true)) {
        return;
    }
    const governor_producer_site_t site = _requests.missing_producer(_settings.care);
    if (site.producer == BUILDING_NONE || !enter_build_mode(site.producer)) {
        return;
    }
    _next_request_day = day + _settings.care.retry_days;
    governor_journal_t::scope_t scope(e_journal_rule_requests, site.producer,
      {{"resource", resource_name(site.resource).c_str()}});
    const tile2i tile = place_near(site.producer, site.center, _settings.care.request_radius);
    report("%s %s, Pharaoh asks for more %s than the city makes", tile.valid() ? "placed" : "no site for",
      e_building_type_tokens.name(site.producer), resource_name(site.resource).c_str());
}

void ai_governor_t::hold_treasury() {
    const int day = simtime().absolute_day(true);
    if (!_settings.hold_funds || day < _next_finance_day) {
        return;
    }
    if (relieve_people()) {
        _next_finance_day = day + _settings.finance_days;
        return;
    }
    const bool can_press = governor_care_t(_settings.care).can_press();
    const auto& finance = city_finance();
    const int treasury = finance.treasury();
    const int tax = city_taxes().tax_percentage;
    const int wages = finance.wages;
    const int kingdom_wages = finance.wages_kingdome;
    const int max_tax = std::min(_settings.max_tax_rate, finance_tax_rules.max_tax_rate);
    if (treasury < _settings.target_funds) {
        if (!can_press) {
            return;
        }
        if (tax < max_tax) {
            events::emit(event_finance_change_tax{1});
            report("treasury %d below %d: tax %d%% -> %d%%", treasury, _settings.target_funds, tax, tax + 1);
            governor_journal().act(e_journal_rule_tax, "raise_tax",
              {{"funds", treasury}, {"from", tax}, {"to", tax + 1}});
        } else if (wages > 0 && wages > kingdom_wages - _settings.wage_cut) {
            events::emit(event_finance_change_wages{-1});
            report("treasury %d below %d: wages %d -> %d", treasury, _settings.target_funds, wages, wages - 1);
            governor_journal().act(e_journal_rule_wages, "lower_wages",
              {{"funds", treasury}, {"from", wages}, {"to", wages - 1}});
        } else {
            return;
        }
    } else if (treasury > _settings.target_funds + _settings.funds_margin) {
        if (wages < kingdom_wages) {
            events::emit(event_finance_change_wages{1});
            report("treasury %d above %d: wages %d -> %d", treasury, _settings.target_funds + _settings.funds_margin,
              wages, wages + 1);
            governor_journal().act(e_journal_rule_wages, "raise_wages",
              {{"funds", treasury}, {"from", wages}, {"to", wages + 1}});
        } else if (tax > finance_tax_rules.initial_tax_rate) {
            events::emit(event_finance_change_tax{-1});
            report("treasury %d above %d: tax %d%% -> %d%%", treasury, _settings.target_funds + _settings.funds_margin,
              tax, tax - 1);
            governor_journal().act(e_journal_rule_tax, "lower_tax",
              {{"funds", treasury}, {"from", tax}, {"to", tax - 1}});
        } else {
            return;
        }
    } else {
        return;
    }
    _next_finance_day = day + _settings.finance_days;
}

void ai_governor_t::note_trade_needs(resource_flags& needed) const {
    for (const scenario_request& request : scenario_requests().visible()) {
        if (request.resource != RESOURCE_TROOPS && request.resource != RESOURCE_DEBEN) {
            needed[request.resource] = true;
        }
    }
    auto& stats = city_building_stats();
    if (city_population().current > 0) {
        for (int i = 0; i < RESOURCES_FOODS_MAX; ++i) {
            const e_resource food = city_resource().allowed_foods(i);
            if (resource_is_food(food) && stats.count_industry_total(food) == 0) {
                needed[food] = true;
            }
        }
    }

    buildings_house_do([&](building_house* house) {
        if (
          !house->base.is_main() || house->house_population() <= 0 || house->type() >= BUILDING_HOUSE_PALATIAL_ESTATE) {
            return;
        }
        const model_house& next = building_house::get_model(house->house_level() + 1);
        const std::pair<int, e_resource> goods[] = {
          {next.pottery, RESOURCE_POTTERY},
          {next.beer, RESOURCE_BEER},
          {next.linen, RESOURCE_LINEN},
          {next.jewelry, RESOURCE_LUXURY_GOODS},
        };
        for (const auto& [amount, good] : goods) {
            if (amount > 0 && stats.count_industry_total(good) == 0) {
                needed[good] = true;
            }
        }
    });

    building_static_params::for_each([&](const building_static_params& params) {
        if (stats.count_total(params.type) <= 0) {
            return;
        }
        for (const e_resource input : {params.input.resource, params.input.resource_second}) {
            if (input != RESOURCE_NONE && stats.count_industry_total(input) == 0) {
                needed[input] = true;
            }
        }
    });
}

void ai_governor_t::set_import(e_resource resource, bool on) {
    const e_trade_status status = city_resource().trade_status[resource];
    if (on) {
        events::emit(event_player_cycle_trade_import{resource});
        return;
    }
    const int cycles = (status == TRADE_STATUS_IMPORT_AS_NEEDED) ? 2 : 1;
    for (int i = 0; i < cycles; ++i) {
        events::emit(event_player_cycle_trade_import{resource});
    }
}

void ai_governor_t::set_export(e_resource resource, int keep) {
    events::emit(event_player_cycle_trade_export{resource});
    events::emit(event_player_cycle_trade_export{resource});
    events::emit(event_player_change_trading_amount{resource, keep - city_resource().trading_amount[resource]});
}

void ai_governor_t::manage_trade() {
    const int day = simtime().absolute_day(true);
    if (!_settings.manage_trade || day < _next_trade_day) {
        return;
    }
    _next_trade_day = day + _settings.trade_days;

    resource_flags needed = {};
    resource_flags surplus = {};
    note_trade_needs(needed);
    const int treasury = city_finance().treasury();
    const bool saving = treasury < _settings.target_funds;
    auto& resources = city_resource();
    int changes = 0;
    for (e_resource r = RESOURCES_MIN; r < RESOURCES_MAX; ++r) {
        const e_trade_status status = resources.trade_status[r];
        const bool importing = status == TRADE_STATUS_IMPORT || status == TRADE_STATUS_IMPORT_AS_NEEDED;
        const int keep = std::max(city_trade().keep_for_export(r), _settings.export_keep);
        const int stored = resources.yards_stored(r);
        surplus[r] = !needed[r] && !importing && stored > keep;
        if (changes >= _settings.trade_changes) {
            continue;
        }
        const xstring what = resource_name(r);
        if (importing && saving && !resource_is_food(r) && empire().can_import_resource(r, true)) {
            set_import(r, false);
            report("treasury %d below %d: import of %s paused", treasury, _settings.target_funds, what.c_str());
            governor_journal().act(e_journal_rule_trade, "pause_import",
              {{"resource", what.c_str()}, {"funds", treasury}});
            ++changes;
        } else if (needed[r] && !importing && !saving && empire().can_import_resource(r, true)) {
            set_import(r, true);
            report("importing %s as needed", what.c_str());
            governor_journal().act(e_journal_rule_trade, "import", {{"resource", what.c_str()}});
            ++changes;
        } else if (surplus[r] && status == TRADE_STATUS_NONE && empire().can_export_resource(r, true)) {
            set_export(r, keep);
            report("exporting %s above %d, stored %d", what.c_str(), keep, stored);
            governor_journal().act(e_journal_rule_trade, "export",
              {{"resource", what.c_str()}, {"keep", keep}, {"stored", stored}});
            ++changes;
        }
    }
    open_trade_route(needed, surplus);
}

void ai_governor_t::open_trade_route(const resource_flags& needed, const resource_flags& surplus) {
    const int day = simtime().absolute_day(true);
    if (!_settings.open_routes || day < _next_route_day) {
        return;
    }
    int best_city = 0;
    int best_cost = 0;
    e_resource best_resource = RESOURCE_NONE;
    bool best_sells = false;
    auto cities = empire().get_cities();
    for (int id = 1; id < (int)cities.size(); ++id) {
        const empire_city& city = cities[id];
        if (!city.in_use || city.is_open || !city.can_trade() || (best_city && city.cost_to_open >= best_cost)) {
            continue;
        }
        for (e_resource r = RESOURCES_MIN; r < RESOURCES_MAX; ++r) {
            const bool sells = needed[r] && city.sells_resource[r] && !empire().can_import_resource(r, true);
            const bool buys = surplus[r] && city.buys_resource[r] && !empire().can_export_resource(r, true);
            if (sells || buys) {
                best_city = id;
                best_cost = city.cost_to_open;
                best_resource = r;
                best_sells = sells;
                break;
            }
        }
    }
    if (!best_city) {
        return;
    }

    const int treasury = city_finance().treasury();
    const bstring32 name = empire_city::get_display_name(cities[best_city].name_id);
    const xstring what = resource_name(best_resource);
    pcstr why = best_sells ? "import" : "export";
    if (treasury - best_cost < _settings.target_funds + _settings.route_margin) {
        report("route to %s for %d would %s %s, treasury %d too low", name.c_str(), best_cost, why, what.c_str(),
          treasury);
        governor_journal().act(e_journal_rule_trade, "route_too_expensive",
          {{"city", name.c_str()}, {"cost", best_cost}, {"for", why}, {"resource", what.c_str()}, {"funds", treasury}});
        return;
    }
    events::emit(event_player_open_trade_route{best_city});
    _next_route_day = day + _settings.route_days;
    report("opened trade route to %s for %d to %s %s", name.c_str(), best_cost, why, what.c_str());
    governor_journal().act(e_journal_rule_trade, "open_route",
      {{"city", name.c_str()}, {"cost", best_cost}, {"for", why}, {"resource", what.c_str()}});
}

void ai_governor_t::after_tick() {
    if (!_active) {
        return;
    }
    const int day = simtime().absolute_day(true);
    if (day == _last_day) {
        return;
    }
    _last_day = day;
    settings();
    governor_journal().open_city(scenario().campaign_scenario_id, scenario().scenario_name.c_str());
    governor_journal().month();
    defend();
    hold_treasury();
    manage_trade();
    answer_requests();
    hold_festivals();

    build_planner& planner = city_planner();
    if (planner.in_progress) {
        return;
    }
    const e_building_type player_mode = planner.build_type;
    clear_ruins();
    cover_risks(true);
    cover_risks(false);
    heal_houses();
    please_gods();
    serve_needs();
    grow_food();
    catch_fish();
    mine_gold();
    build_housing();
    if (city_planner().build_type != player_mode) {
        if (city_planner().in_progress) {
            city_planner().construction_cancel();
        }
        enter_build_mode(player_mode);
    }
}
