#include "game/reference_governor.h"

#include "building/building.h"
#include "building/building_static_params.h"
#include "building/building_storage.h"
#include "building/construction/build_planner.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_figures.h"
#include "city/city_finance.h"
#include "city/city_labor.h"
#include "city/city_population.h"
#include "city/city_resource.h"
#include "city/city_resource_handle.h"
#include "city/map.h"
#include "core/calc.h"
#include "empire/empire.h"
#include "empire/trade_prices.h"
#include "figure/figure.h"
#include "figuretype/figure_trader_ship.h"
#include "game/governor_journal.h"
#include "game/reference_playthrough.h"
#include "game/simulation_time.h"
#include "grid/building.h"
#include "grid/grid.h"
#include "grid/terrain.h"
#include "scenario/scenario.h"

#include <algorithm>

static constexpr int SOURCE_RIM_COST = 4;

bool reference_governor_t::touches_terrain(tile2i tile, int size, int terrain) {
    for (int y = -1; y <= size; ++y) {
        for (int x = -1; x <= size; ++x) {
            const tile2i at(tile.x() + x, tile.y() + y);
            if (map_grid_is_inside(at, vec2i{1, 1}) && map_terrain_is(at, terrain)) {
                return true;
            }
        }
    }
    return false;
}

int reference_governor_t::source_rim(tile2i tile, int size) {
    int count = 0;
    for (int i = 0; i < size * size; ++i) {
        count += touches_terrain(tile2i(tile.x() + i % size, tile.y() + i / size), 1, TERRAIN_ROCK | TERRAIN_ORE);
    }
    return count;
}

int reference_governor_t::yards_for(e_resource resource, tile2i center) {
    const governor_ground_t& ground = ground_near(center);
    int count = 0;
    buildings_valid_do(
      [&](building& b) {
          building_storage* storage = b.is_main() ? b.dcast_storage() : nullptr;
          count += storage && &ground_near(b.tile) == &ground
                   && (!_rules.storage.reach || calc_maximum_distance(b.tile, center) <= _rules.storage.reach)
                   && building_storage_get(storage->storage_id())->resource_state[resource] == STORAGE_STATE_ACCEPT;
      },
      BUILDING_STORAGE_YARD);
    return count;
}

tile2i reference_governor_t::works_center(const governor_chain_t& chain) const {
    if (_works_site.valid()) {
        return _works_site;
    }
    const auto& needs = building_static_params::get(chain.producer).needs;
    if (!needs.rock && !needs.ore && !_docks.empty() && (by_sea(chain.seller) || by_sea(chain.buyer))) {
        return main_dock();
    }
    tile2i center = tile2i::invalid;
    for (const e_resource resource : {chain.product, chain.raw}) {
        buildings_valid_do([&](building& b) {
            if (!center.valid() && b.is_main() && resource != RESOURCE_NONE && b.output.resource == resource) {
                center = b.tile;
            }
        });
    }
    return center.valid() ? center : city_center();
}

int reference_governor_t::place_works(reference_playthrough_t& ref, e_building_type type, tile2i center) {
    const auto& params = building_static_params::get(type);
    const int size = params.building_size;
    placement_t wish{type, center, _rules.works.radius, _rules.town.link, _rules.town.link_cost};
    if (params.needs.rock || params.needs.ore) {
        wish.radius = _rules.works.source_radius;
        wish.link = _rules.works.source_radius;
        const e_resource resource = params.output.resource;
        wish.fits = [size, resource](tile2i tile) {
            for (int i = 0; i < size * size; ++i) {
                if (governor_ground_t::deposit(resource, tile2i(tile.x() + i % size, tile.y() + i / size))) {
                    return true;
                }
            }
            return false;
        };
        wish.worth = [size](tile2i tile) { return -source_rim(tile, size) * SOURCE_RIM_COST; };
    } else if (params.needs.shoreline) {
        wish.radius = 0;
        wish.link = _rules.works.source_radius;
    } else if (params.flags.is_harvester && _rules.works.harvest.walk_cost) {
        const governor_harvest_rules_t& harvest = _rules.works.harvest;
        const governor_ground_t& ground = ground_near(center);
        const std::vector<int16_t> walks = ground.harvest_walks(params.output.resource);
        wish.radius = harvest.radius ? harvest.radius : wish.radius;
        wish.worth = [&walks, &harvest](tile2i tile) {
            const int walk = walks[tile.grid_offset()];
            return -harvest.walk_cost * (walk < 0 ? map_grid_width() : walk);
        };
        if (harvest.reach) {
            placement_t close = wish;
            close.fits = [&](tile2i tile) {
                for (int i = 0; i < size * size; ++i) {
                    const tile2i at(tile.x() + i % size, tile.y() + i / size);
                    if (!ground.buildable(at) || _districts.source(at)) {
                        return false;
                    }
                }
                const int walk = walks[tile.grid_offset()];
                return walk >= 0 && walk <= harvest.reach;
            };
            if (const int bid = place_linked(ref, close)) {
                return bid;
            }
        }
        return place_linked(ref, wish);
    }
    int bid = place_linked(ref, wish);
    if (bid || !wish.fits) {
        return bid;
    }
    if (_landing.valid()) {
        wish.center = city_map().entry_point;
        bid = place_linked(ref, wish);
    }
    for (size_t i = 0; i < _shores.size() && !bid; ++i) {
        wish.center = _shores[i].landing;
        bid = place_linked(ref, wish);
    }
    if (!bid && _rules.crossing.sources) {
        cross_to_source(ref, type, wish.fits);
    }
    return bid;
}

bool reference_governor_t::open_partner(reference_playthrough_t& ref, int id) {
    empire_city* city = id ? empire().city(id) : nullptr;
    if (!city || city->is_open) {
        return false;
    }
    reference_row_t row = {};
    row.city = id;
    const xstring err = ref.open_trade(row);
    report(ref, "works", "opened city=%d cost=%d funds=%d %s", id, (int)city->cost_to_open, city_finance().treasury(),
      err.c_str());
    governor_journal().act(e_journal_rule_works, "open_route",
      {{"city", id}, {"cost", (int)city->cost_to_open}, {"funds", city_finance().treasury()}, {"error", err.c_str()}});
    return true;
}

bool reference_governor_t::trade_in(reference_playthrough_t& ref, pcstr action, e_resource resource, int amount) {
    reference_row_t row = {};
    row.action = action;
    row.resource = resource;
    row.amount = amount;
    const xstring err = ref.set_trade(row);
    if (!err.empty()) {
        report(ref, "works", "%s %s failed %s", action, resource_name(resource).c_str(), err.c_str());
        governor_journal().act(e_journal_rule_trade, "trade_failed",
          {{"action", action}, {"resource", resource_name(resource).c_str()}, {"error", err.c_str()}});
    }
    return err.empty();
}

bool reference_governor_t::build_yard(reference_playthrough_t& ref, e_resource resource, tile2i center) {
    if (resource == RESOURCE_NONE) {
        return true;
    }
    if (sea_trade(resource) && !_docks.empty()) {
        center = main_dock();
    }
    if (yards_for(resource, center) > 0) {
        return true;
    }
    const int bid = place_works(ref, BUILDING_STORAGE_YARD, center);
    if (bid) {
        ref.accept_only(bid, resource);
    }
    return false;
}

void reference_governor_t::choose_works(reference_playthrough_t& ref) {
    const governor_trade_t trade(_rules.works);
    if (!trade.wants_jobs()) {
        _savings = 0;
        return;
    }
    const std::vector<governor_chain_t> chains = trade.chains();
    bool idle = false;
    buildings_valid_do([&](building& b) {
        idle |= b.is_main() && !b.num_workers && hamlet_homes(b.tile) < std::max(1, _rules.town.hamlet_lots)
                && std::any_of(
                  chains.begin(), chains.end(), [&](const governor_chain_t& c) { return c.producer == b.type; });
    });
    if (idle) {
        return;
    }
    const e_resource home = trade.missing_home_good();
    const int funds = city_finance().treasury();
    for (const bool for_home : {true, false}) {
        for (const governor_chain_t& chain : chains) {
            const int cost = calc_adjust_with_percentage(chain.opening, _rules.works.opening_reserve)
                             + building_static_params::get(chain.producer).get_cost();
            const bool barred
              = std::find(_works_barred.begin(), _works_barred.end(), chain.producer) != _works_barred.end();
            if (barred || (for_home ? chain.product != home : (!chain.buyer && !chain.feeds) || chain.income <= 0)) {
                continue;
            }
            if (funds < cost + _rules.works.funds) {
                if (!chain.opening || !_rules.works.save_people
                    || city_population().current * 1000 < _rules.works.save_people * cost) {
                    continue;
                }
                if (!_savings) {
                    report(ref, "works", "saves %d for %s funds=%d", cost + _rules.works.funds,
                      e_building_type_tokens.name(chain.producer), funds);
                    governor_journal().act(e_journal_rule_works, "save_for",
                      {{"producer", e_building_type_tokens.name(chain.producer), "BUILDING_"},
                        {"savings", cost + _rules.works.funds}, {"funds", funds}});
                }
                _savings = cost + _rules.works.funds;
                return;
            }
            _savings = 0;
            _works = chain;
            report(ref, "works", "chose %s income=%d opening=%d buyer=%d seller=%d home=%d pop=%d unemployment=%d",
              e_building_type_tokens.name(chain.producer), chain.income, chain.opening, chain.buyer, chain.seller,
              (int)for_home, city_population().current, city_labor().unemployment_percentage);
            governor_journal().act(e_journal_rule_works, "choose",
              {{"producer", e_building_type_tokens.name(chain.producer), "BUILDING_"}, {"income", chain.income},
                {"opening", chain.opening}, {"buyer", chain.buyer}, {"seller", chain.seller}, {"home", (int)for_home},
                {"pop", city_population().current}, {"unemployment", city_labor().unemployment_percentage}});
            return;
        }
    }
}

bool reference_governor_t::by_sea(int city) {
    return city && empire().city(city)->is_sea_trade;
}

bool reference_governor_t::sea_trade(e_resource resource) {
    const auto cities = empire().get_cities();
    return std::any_of(cities.begin(), cities.end(), [&](const empire_city& city) {
        return city.in_use && city.is_open && city.is_sea_trade
               && (city.buys_resource[resource] || city.sells_resource[resource]);
    });
}

void reference_governor_t::watch_ships() {
    if (!_rules.works.dock_wait) {
        return;
    }
    bool queued = false;
    for (const figure* f : map_figures()) {
        queued |= f->type == FIGURE_TRADE_SHIP
                  && (f->action_state == ACTION_113_TRADE_SHIP_GOING_TO_DOCK_QUEUE
                      || f->action_state == ACTION_114_TRADE_SHIP_ANCHORED);
    }
    _queue_days = queued ? _queue_days + 1 : 0;
    if (_queue_days >= _rules.works.dock_wait) {
        _queue_days = 0;
        _wanted_docks = std::min((int)_docks.size(), city_building_stats().count_total(BUILDING_DOCK) + 1);
    }
}

bool reference_governor_t::keep_docks(reference_playthrough_t& ref) {
    const auto cities = empire().get_cities();
    const bool sails = std::any_of(cities.begin(), cities.end(),
      [](const empire_city& city) { return city.in_use && city.is_open && city.is_sea_trade; });
    if (!sails || city_building_stats().count_total(BUILDING_DOCK) >= _wanted_docks) {
        return false;
    }
    for (const tile2i& dock : _docks) {
        const building* b = building_get(map_building_at(dock));
        if (b && b->is_valid() && b->type == BUILDING_DOCK) {
            continue;
        }
        clear_ruin(ref, dock, building_static_params::get(BUILDING_DOCK).building_size);
        const bool built = place_works(ref, BUILDING_DOCK, dock) > 0;
        report(ref, "works", "%s a dock at %d,%d", built ? "added" : "no_site for", dock.x(), dock.y());
        if (built) {
            return true;
        }
    }
    return false;
}

void reference_governor_t::keep_works(reference_playthrough_t& ref) {
    if (!_rules.works.people || _day < _next_keep_day || _works.producer != BUILDING_NONE
        || !affordable(BUILDING_STORAGE_YARD, _rules.works.funds)) {
        return;
    }
    _next_keep_day = _day + _rules.works.days;
    if (keep_docks(ref)) {
        return;
    }
    std::vector<std::pair<e_resource, tile2i>> goods;
    buildings_valid_do([&](building& b) {
        if (!b.is_main() || b.output.resource == RESOURCE_NONE || resource_is_food(b.output.resource)
            || building_static_params::get(b.type).flags.is_farm) {
            return;
        }
        goods.push_back({b.output.resource, b.tile});
        if (b.input.resource != RESOURCE_NONE && governor_trade_t::producer_of(b.input.resource) == BUILDING_NONE) {
            goods.push_back({b.input.resource, b.tile});
        }
    });
    for (const auto& good : goods) {
        build_yard(ref, good.first, good.second);
        if (ref.built_today()) {
            report(ref, "works", "added a yard for %s near %d,%d", resource_name(good.first).c_str(), good.second.x(),
              good.second.y());
            return;
        }
    }
    _next_keep_day = _day + _rules.works.retry_days;
}

void reference_governor_t::guard_works(reference_playthrough_t& ref) {
    if (!_rules.works.guard_radius || _day < _next_guard_day) {
        return;
    }
    _next_guard_day = _day + _rules.works.days;
    for (const e_building_type guard : {BUILDING_FIREHOUSE, BUILDING_ARCHITECT_POST}) {
        if (!affordable(guard, _rules.works.guard_funds)) {
            return;
        }
        if (guard == BUILDING_ARCHITECT_POST && governor_architects_t(_rules.site.architects).enabled()) {
            const auto works = [&](building& b) {
                return (b.num_workers > 0 || (_rules.repair.days && !b.max_workers && repairs(b)))
                       && !_districts.reserved(b.tile);
            };
            place_architect(ref, works, city_population().current);
            return;
        }
        tile2i bare = tile2i::invalid;
        buildings_valid_do([&](building& b) {
            const auto& params = building_static_params::get(b.type);
            const int risk = guard == BUILDING_FIREHOUSE ? params.fire_risk.get() : params.damage_risk.get();
            if (!bare.valid() && b.is_main()
                && (b.num_workers > 0 || (_rules.repair.days && !b.max_workers && repairs(b))) && risk > 0
                && !b.is_floodplain_farm() && !_districts.reserved(b.tile)
                && !covered(b.tile, guard, _rules.works.guard_radius)) {
                bare = b.tile;
            }
        });
        if (bare.valid()) {
            const bool placed
              = place_linked(ref, {guard, bare, _rules.works.guard_radius, _rules.town.link, _rules.town.link_cost})
                > 0;
            report(ref, "works", "%s %s near %d,%d", placed ? "guard" : "no_site", e_building_type_tokens.name(guard),
              bare.x(), bare.y());
            _next_guard_day = _day + (placed ? _rules.works.days : _rules.works.retry_days);
            return;
        }
    }
}

bool reference_governor_t::build_chain(reference_playthrough_t& ref, e_resource resource, bool feeds) {
    const e_building_type producer = governor_trade_t::producer_of(resource);
    if (producer == BUILDING_NONE) {
        return false;
    }
    const governor_trade_t trade(_rules.works);
    governor_chain_t chain{producer, resource, building_static_params::get(producer).input.resource};
    if (chain.raw != RESOURCE_NONE) {
        if (governor_trade_t::producer_of(chain.raw) == BUILDING_NONE) {
            chain.seller = trade.seller(chain.raw);
            if (!chain.seller) {
                return false;
            }
        } else if (!trade.supplied(chain)) {
            return build_chain(ref, chain.raw, true);
        }
    }
    if (governor_trade_t::producers(resource)) {
        return false;
    }
    _works = chain;
    _works.feeds = feeds;
    report(ref, "goal", "chose %s for %s", e_building_type_tokens.name(producer), resource_name(resource).c_str());
    governor_journal().act(e_journal_rule_goal, "choose",
      {{"producer", e_building_type_tokens.name(producer), "BUILDING_"},
        {"resource", resource_name(resource).c_str()}});
    return true;
}

bool reference_governor_t::chase_goal(reference_playthrough_t& ref) {
    const auto& goals = _rules.works.goals;
    while (_goal < (int)goals.size() && city_resource().yards_stored(goals[_goal].resource) >= goals[_goal].amount) {
        report(ref, "goal", "reached %s %d", resource_name(goals[_goal].resource).c_str(), goals[_goal].amount);
        ++_goal;
    }
    if (_goal >= (int)goals.size()) {
        return false;
    }
    const governor_stock_goal_t& goal = goals[_goal];
    if (governor_trade_t::producer_of(goal.resource) != BUILDING_NONE) {
        if (build_chain(ref, goal.resource)) {
            return true;
        }
        tile2i site = tile2i::invalid;
        buildings_valid_do([&](building& b) {
            if (!site.valid() && b.is_main() && b.output.resource == goal.resource) {
                site = b.tile;
            }
        });
        if (!site.valid()) {
            return false;
        }
        build_yard(ref, goal.resource, site);
        return ref.built_today();
    }
    const int id = governor_trade_t(_rules.works).seller(goal.resource);
    if (!id) {
        return false;
    }
    const empire_city* city = empire().city(id);
    if (!city->is_open) {
        const int needed = city->cost_to_open + _rules.works.funds;
        if (city_finance().treasury() < needed) {
            _hold = std::max(_hold, needed);
            return true;
        }
        return open_partner(ref, id);
    }
    if (city_resource_handle{goal.resource}.trade_status() != TRADE_STATUS_IMPORT) {
        const int stock = std::max(goal.amount, _rules.works.import_stock);
        if (trade_in(ref, "import", goal.resource, stock)) {
            report(ref, "goal", "import %s stock=%d", resource_name(goal.resource).c_str(), stock);
            governor_journal().act(e_journal_rule_goal, "import",
              {{"resource", resource_name(goal.resource).c_str()}, {"stock", stock}});
        }
        return true;
    }
    build_yard(ref, goal.resource, city_center());
    return ref.built_today();
}

bool reference_governor_t::can_invest(int cost, int income) const {
    const int left = city_finance().treasury() - cost;
    const governor_export_rules_t& rules = _rules.works.exports;
    return left >= _rules.works.funds
           || (rules.credit && left >= -rules.credit
               && income * rules.payback >= cost * simulation_time_t::months_in_year);
}

int reference_governor_t::goods_income(e_resource resource, int city) const {
    const int made = governor_trade_t::producers(resource)
                     * governor_trade_t::yearly_output(governor_trade_t::producer_of(resource));
    const int sales
      = std::min(empire().city(city)->get_route().limit(resource), city_resource().yards_stored(resource) + made);
    return sales * trade_prices().sell(resource) / UNITS_PER_LOAD;
}

bool reference_governor_t::widen_exports(reference_playthrough_t& ref) {
    const governor_trade_t trade(_rules.works);
    for (const governor_export_t& plan : _exports.plans(_rules.works.exports, trade)) {
        const pcstr narrow = e_export_narrow_tokens.name(plan.narrow);
        if (plan.good != _export_good || plan.narrow != _export_narrow) {
            _export_good = plan.good;
            _export_narrow = plan.narrow;
            report(ref, "exports", "%s quota=%d sold=%d stock=%d forecast=%d income=%d narrow=%s",
              resource_name(plan.good).c_str(), plan.quota, plan.sold, plan.stock, plan.forecast, plan.income, narrow);
            governor_journal().act(e_journal_rule_exports, "judge",
              {{"good", resource_name(plan.good).c_str()}, {"quota", plan.quota}, {"sold", plan.sold},
                {"stock", plan.stock}, {"forecast", plan.forecast}, {"income", plan.income},
                {"investment", plan.investment}, {"narrow", narrow, "e_export_narrow_"}});
        }
        if (plan.narrow == e_export_narrow_sales || plan.narrow == e_export_narrow_staff) {
            continue;
        }
        const e_building_type type = plan.link.producer;
        const bool barred = std::find(_works_barred.begin(), _works_barred.end(), type) != _works_barred.end();
        const int cost = plan.city ? plan.investment : building_static_params::get(type).get_cost();
        if (!plan.city && (barred || refuses_hire(type))) {
            continue;
        }
        if (!can_invest(cost, plan.income)) {
            _hold = std::max(_hold, cost + _rules.works.funds);
            return false;
        }
        if (plan.city) {
            return open_partner(ref, plan.city);
        }
        _works = plan.link;
        _exports.widened(plan.good, _rules.works.exports.settle_months);
        report(ref, "works", "export capacity %s for %s", e_building_type_tokens.name(type),
          resource_name(plan.good).c_str());
        governor_journal().act(e_journal_rule_exports, "widen",
          {{"producer", e_building_type_tokens.name(type), "BUILDING_"}, {"good", resource_name(plan.good).c_str()},
            {"narrow", narrow, "e_export_narrow_"}, {"funds", city_finance().treasury()}});
        return true;
    }
    return false;
}

bool reference_governor_t::build_exports(reference_playthrough_t& ref) {
    if (_rules.works.exports.horizon) {
        return widen_exports(ref);
    }
    if (!_rules.works.export_capacity) {
        return false;
    }
    governor_chain_t wanted;
    building_static_params::for_each([&](const building_static_params& params) {
        const e_resource product = params.output.resource;
        if (wanted.producer != BUILDING_NONE || product == RESOURCE_NONE || params.flags.is_farm
            || resource_is_food(product) || params.input.resource_second != RESOURCE_NONE
            || governor_trade_t::producer_of(product) != params.type) {
            return;
        }
        const int room = governor_trade_t::export_room(product);
        const int output = governor_trade_t::yearly_output(params.type);
        const int makers = governor_trade_t::producers(product);
        if (!room || !output || makers * output >= room) {
            return;
        }
        const e_resource raw = params.input.resource;
        const e_building_type source = raw == RESOURCE_NONE ? BUILDING_NONE : governor_trade_t::producer_of(raw);
        if (raw != RESOURCE_NONE && source == BUILDING_NONE) {
            return;
        }
        if (source != BUILDING_NONE
            && governor_trade_t::producers(raw) * governor_trade_t::yearly_output(source) < (makers + 1) * output) {
            wanted = {source, raw};
            wanted.feeds = true;
        } else {
            wanted = {params.type, product, raw};
        }
        wanted.exports = true;
    });
    if (wanted.producer == BUILDING_NONE || !affordable(wanted.producer, _rules.works.funds)) {
        return false;
    }
    _works = wanted;
    report(ref, "works", "export capacity %s for %s", e_building_type_tokens.name(wanted.producer),
      resource_name(wanted.product).c_str());
    governor_journal().act(e_journal_rule_works, "export_capacity",
      {{"producer", e_building_type_tokens.name(wanted.producer), "BUILDING_"},
        {"resource", resource_name(wanted.product).c_str()}});
    return true;
}

bool reference_governor_t::sell_surplus(reference_playthrough_t& ref) {
    if (!_rules.works.sell_stock) {
        return false;
    }
    const governor_trade_t trade(_rules.works);
    for (int r = RESOURCES_MIN; r < RESOURCES_MAX; ++r) {
        const e_resource resource = (e_resource)r;
        const int id = trade.buyer(resource);
        if (!id || city_resource().yards_stored(resource) < _rules.works.sell_stock
            || !governor_trade_t::producers(resource)) {
            continue;
        }
        const empire_city* city = empire().city(id);
        if (!city->is_open) {
            if (!can_invest(city->cost_to_open, goods_income(resource, id))) {
                _hold = std::max(_hold, city->cost_to_open + _rules.works.funds);
                continue;
            }
            return open_partner(ref, id);
        }
        if (city_resource_handle{resource}.trade_status() == TRADE_STATUS_EXPORT) {
            continue;
        }
        const bool home = std::any_of(_rules.works.home.begin(), _rules.works.home.end(),
          [&](const governor_home_good_t& good) { return good.resource == resource; });
        const int keep = home ? _rules.works.home_stock : 0;
        if (trade_in(ref, "export", resource, keep)) {
            report(ref, "works", "export %s keep=%d stock=%d", resource_name(resource).c_str(), keep,
              city_resource().yards_stored(resource));
            governor_journal().act(e_journal_rule_works, "export",
              {{"resource", resource_name(resource).c_str()}, {"keep", keep},
                {"stock", city_resource().yards_stored(resource)}});
        }
        return true;
    }
    return false;
}

void reference_governor_t::check_works(reference_playthrough_t& ref) {
    check_storage(ref);
    if (one_building_per_day() && ref.built_today()) {
        return;
    }
    watch_ships();
    if (!_rules.works.people || _day < _next_works_day) {
        return;
    }
    if (_works.producer == BUILDING_NONE) {
        _next_works_day = _day + _rules.works.days;
        _hold = _goal < (int)_rules.works.goals.size() ? _rules.works.goal_funds : 0;
        const bool done = _rules.works.goals_first ? chase_goal(ref) || sell_surplus(ref) || build_exports(ref)
                                                   : sell_surplus(ref) || build_exports(ref) || chase_goal(ref);
        if (done) {
            return;
        }
        choose_works(ref);
        return;
    }
    if (open_partner(ref, _works.buyer) || open_partner(ref, _works.seller)) {
        return;
    }
    const tile2i center = works_center(_works);
    for (const int id : {_works.buyer, _works.seller}) {
        if (id && empire().city(id)->is_sea_trade && !city_building_stats().count_total(BUILDING_DOCK)) {
            if (_docks.empty() || !place_works(ref, BUILDING_DOCK, main_dock())) {
                bar_works(ref, "no_dock");
            }
            return;
        }
    }
    if (_works.seller) {
        trade_in(ref, "import", _works.raw, governor_trade_t(_rules.works).raw_stock(_works));
    }
    if (_works.buyer) {
        const bool home = std::any_of(_rules.works.home.begin(), _rules.works.home.end(),
          [&](const governor_home_good_t& good) { return good.resource == _works.product; });
        trade_in(ref, "export", _works.product, home ? _rules.works.home_stock : 0);
    }
    if (!_works_site.valid()) {
        if (refuses_hire(_works.producer)) {
            _next_works_day = _day + _rules.works.days;
            return;
        }
        const int bid = place_works(ref, _works.producer, center);
        if (bid) {
            _works_site = building_get(bid)->tile;
        } else if (!ref.built_today()) {
            bar_works(ref, "no_site");
        }
        return;
    }
    if (!build_yard(ref, _works.seller ? _works.raw : RESOURCE_NONE, center)
        || (!_works.feeds && !build_yard(ref, _works.product, center))) {
        if (!ref.built_today()) {
            bar_works(ref, "no_yard");
        }
        return;
    }
    _works = {};
    _works_site = tile2i::invalid;
    _next_works_day = _day + _rules.works.days;
}

void reference_governor_t::bar_works(reference_playthrough_t& ref, pcstr why) {
    governor_journal().detail(why);
    report(ref, "works", "%s for %s sites=%d %s", why, e_building_type_tokens.name(_works.producer), _sites,
      city_planner().warning().c_str());
    if (_works_barred.size() == _works_barred.capacity()) {
        _works_barred.clear();
    }
    _works_barred.push_back(_works.producer);
    _works = {};
    _works_site = tile2i::invalid;
    _next_works_day = _day + _rules.works.retry_days;
}

void reference_governor_t::update_reserve() {
    _reserve = 0;
    if (!_rules.works.opening_margin) {
        return;
    }
    int cheapest = 0;
    for (const empire_city& city : empire().get_cities()) {
        if (!city.in_use || !city.can_trade() || city.route_id <= 0) {
            continue;
        }
        if (city.is_open) {
            return;
        }
        bool wanted = false;
        for (const governor_stock_goal_t& goal : _rules.works.goals) {
            wanted |= city.sells_resource[goal.resource];
        }
        for (int r = RESOURCES_MIN; r < RESOURCES_MAX && !wanted; ++r) {
            wanted |= city.buys_resource[r] && governor_trade_t::producer_of((e_resource)r) != BUILDING_NONE;
        }
        if (wanted && (!cheapest || city.cost_to_open < cheapest)) {
            cheapest = city.cost_to_open;
        }
    }
    _reserve = cheapest ? cheapest + _rules.works.opening_margin : 0;
}
