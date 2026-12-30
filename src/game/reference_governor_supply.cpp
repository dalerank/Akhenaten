#include "game/reference_governor.h"

#include "building/building_granary.h"
#include "building/building_static_params.h"
#include "building/building_storage_yard.h"
#include "building/monuments.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_finance.h"
#include "city/city_population.h"
#include "city/city_resource.h"
#include "city/city_resource_handle.h"
#include "core/calc.h"
#include "empire/empire.h"
#include "empire/empire_city.h"
#include "empire/trade_prices.h"
#include "game/governor_journal.h"
#include "game/reference_playthrough.h"
#include "grid/grid.h"
#include "scenario/request.h"

#include <algorithm>
#include <vector>

bool reference_governor_t::sold_to_us(e_resource resource) {
    const auto cities = empire().get_cities();
    return std::any_of(cities.begin(), cities.end(),
      [&](const empire_city& city) { return city.in_use && city.is_open && city.sells_resource[resource]; });
}

void reference_governor_t::stop_import(e_resource resource) {
    city_resource_handle handle{resource};
    for (int click = 0; click < 3 && handle.trade_status() == TRADE_STATUS_IMPORT; ++click) {
        handle.cycle_trade_import();
    }
}

bool reference_governor_t::supply(reference_playthrough_t& ref, e_resource resource, int stock) {
    city_resource_handle handle{resource};
    if (handle.trade_status() != TRADE_STATUS_IMPORT) {
        if (!trade_in(ref, "import", resource, stock)) {
            return false;
        }
        _supplies.push_back(resource);
        report(ref, "supply", "import %s stock=%d funds=%d", resource_name(resource).c_str(), stock,
          city_finance().treasury());
        governor_journal().act(e_journal_rule_supply, "import",
          {{"resource", resource_name(resource).c_str()}, {"stock", stock}, {"funds", city_finance().treasury()}});
    }
    if (affordable(BUILDING_STORAGE_YARD, _rules.supply.funds)) {
        build_yard(ref, resource, city_center());
    }
    return true;
}

bool reference_governor_t::lacks_good(const governor_home_good_t& good) const {
    const bool buying = std::find(_supplies.begin(), _supplies.end(), good.resource) != _supplies.end();
    const int share = buying ? 1 : 2;
    return _rules.supply.goods_stock && city_population().current >= good.people && sold_to_us(good.resource)
           && (!_rules.supply.goods_unmade || governor_trade_t::producer_of(good.resource) == BUILDING_NONE)
           && city_finance().treasury() * (3 - share) >= _rules.supply.goods_funds
           && city_resource().yards_stored(good.resource) * share < _rules.supply.goods_stock;
}

void reference_governor_t::balance_home_goods(reference_playthrough_t& ref) {
    if (!_rules.works.home_plenty) {
        return;
    }
    const governor_trade_t trade(_rules.works);
    for (const governor_home_good_t& good : _rules.works.home) {
        governor_chain_t chain{governor_trade_t::producer_of(good.resource), good.resource};
        if (chain.producer == BUILDING_NONE || !governor_trade_t::producers(good.resource)) {
            continue;
        }
        chain.raw = building_static_params::get(chain.producer).input.resource;
        if (!trade.only_for_home(chain)) {
            continue;
        }
        const bool buying = city_resource_handle{chain.raw}.trade_status() == TRADE_STATUS_IMPORT;
        if (buying && trade.plenty(good.resource)) {
            stop_import(chain.raw);
            report(ref, "supply", "enough %s, no more %s", resource_name(good.resource).c_str(),
              resource_name(chain.raw).c_str());
            governor_journal().act(e_journal_rule_supply, "stop_import",
              {{"resource", resource_name(chain.raw).c_str()}, {"enough", resource_name(good.resource).c_str()}});
        } else if (!buying && city_resource().yards_stored(good.resource) < _rules.works.home_stock) {
            trade_in(ref, "import", chain.raw, trade.raw_stock(chain));
        }
    }
}

bool reference_governor_t::open_seller(reference_playthrough_t& ref) {
    if (!_rules.supply.open_funds) {
        return false;
    }
    const governor_trade_t trade(_rules.works);
    for (const governor_home_good_t& good : _rules.works.home) {
        if (city_population().current < good.people || sold_to_us(good.resource)
            || governor_trade_t::producer_of(good.resource) != BUILDING_NONE
            || city_resource().yards_stored(good.resource) >= _rules.supply.goods_stock) {
            continue;
        }
        const int id = trade.seller(good.resource);
        if (id && city_finance().treasury() >= empire().city(id)->cost_to_open + _rules.supply.open_funds) {
            return open_partner(ref, id);
        }
    }
    return false;
}

int reference_governor_t::monument_order(e_resource resource) const {
    const governor_supply_rules_t& rules = _rules.supply;
    const int funds = city_finance().treasury();
    if (!rules.monument_reserve) {
        return funds < rules.monument_pause_below ? 0 : rules.monument_stock;
    }
    const int loads = (funds - rules.monument_reserve - _hold) / std::max(1, trade_prices().buy(resource));
    return loads <= 0 ? 0
                      : std::min(rules.monument_stock, city_resource().yards_stored(resource) + loads * UNITS_PER_LOAD);
}

void reference_governor_t::supply_monument(reference_playthrough_t& ref) {
    if (!_rules.supply.monument_stock) {
        return;
    }
    const building* site = unfinished_monument();
    if (!site) {
        return;
    }
    for (int r = RESOURCES_MIN; r < RESOURCES_MAX && !ref.built_today(); ++r) {
        const e_resource resource = (e_resource)r;
        if (monument_missing(resource) <= 0 || governor_trade_t::producers(resource) || !sold_to_us(resource)) {
            continue;
        }
        city_resource_handle handle{resource};
        const int order = monument_order(resource);
        if (!order) {
            stop_import(resource);
            continue;
        }
        const bool starts = handle.trade_status() != TRADE_STATUS_IMPORT;
        if (starts || handle.trading_amount() != order) {
            trade_in(ref, "import", resource, order);
        }
        if (starts) {
            report(ref, "supply", "monument %s stock=%d missing=%d", resource_name(resource).c_str(), order,
              monument_missing(resource));
            governor_journal().act(e_journal_rule_supply, "monument_import",
              {{"resource", resource_name(resource).c_str()}, {"stock", order},
                {"missing", monument_missing(resource)}});
        }
        build_yard(ref, resource, site->tile);
    }
}

void reference_governor_t::check_supply(reference_playthrough_t& ref) {
    if (!_rules.supply.days || _day < _next_supply_day) {
        return;
    }
    _next_supply_day = _day + _rules.supply.days;
    balance_home_goods(ref);
    supply_monument(ref);
    if (open_seller(ref)) {
        return;
    }
    const bool rich = city_finance().treasury() >= _rules.supply.funds;
    const bool hungry = city_population().current >= _rules.supply.people
                        && city_resource().food_supply_months < _rules.supply.food_months;
    svector<e_resource, 16> needed;
    if (rich && hungry) {
        for (int r = RESOURCES_FOOD_MIN; r < RESOURCES_FOODS_MAX; ++r) {
            if (sold_to_us((e_resource)r)) {
                needed.push_back((e_resource)r);
            }
        }
    }
    const size_t foods = needed.size();
    for (const scenario_request& request : scenario_requests().visible()) {
        if (needed.size() < needed.capacity() && _requests.wants(request.resource) && sold_to_us(request.resource)
            && !governor_trade_t::producers(request.resource)) {
            needed.push_back(request.resource);
        }
    }
    const size_t requested = needed.size();
    for (const governor_home_good_t& good : _rules.works.home) {
        if (needed.size() < needed.capacity() && lacks_good(good)) {
            needed.push_back(good.resource);
        }
    }
    for (size_t i = 0; i < needed.size() && !ref.built_today(); ++i) {
        const int stock = i < foods       ? _rules.supply.food_stock
                          : i < requested ? request_stock(needed[i])
                                          : _rules.supply.goods_stock;
        supply(ref, needed[i], stock);
    }
    svector<e_resource, 16> kept;
    for (const e_resource resource : _supplies) {
        const bool plenty
          = !resource_is_food(resource) || !rich || city_resource().food_supply_months > 2 * _rules.supply.food_months;
        if (std::find(needed.begin(), needed.end(), resource) == needed.end() && plenty) {
            stop_import(resource);
            report(ref, "supply", "stop %s funds=%d", resource_name(resource).c_str(), city_finance().treasury());
            governor_journal().act(e_journal_rule_supply, "stop_import",
              {{"resource", resource_name(resource).c_str()}, {"funds", city_finance().treasury()}});
        } else {
            kept.push_back(resource);
        }
    }
    _supplies = kept;
}

int reference_governor_t::request_stock(e_resource resource) {
    int amount = 0;
    for (const scenario_request& request : scenario_requests().visible()) {
        if (request.resource == resource) {
            amount = std::max(amount, request.resource_amount());
        }
    }
    return amount;
}

bool reference_governor_t::flows_in(e_resource resource) {
    if (city_resource_handle{resource}.trade_status() == TRADE_STATUS_IMPORT) {
        return true;
    }
    bool made = false;
    buildings_valid_do([&](building& b) { made |= b.is_main() && b.num_workers > 0 && b.output.resource == resource; });
    return made;
}

int reference_governor_t::yard_room(e_resource resource, int& yards) {
    int room = 0;
    yards = 0;
    buildings_valid_do(
      [&](building& b) {
          building_storage_yard* yard = b.is_main() ? b.dcast_storage_yard() : nullptr;
          if (yard && building_storage_get(yard->storage_id())->resource_state[resource] == STORAGE_STATE_ACCEPT) {
              ++yards;
              room += yard->freespace(resource);
          }
      },
      BUILDING_STORAGE_YARD);
    return room;
}

int reference_governor_t::granary_room(int& granaries) {
    int room = 0;
    granaries = 0;
    buildings_valid_do(
      [&](building& b) {
          building_granary* granary = b.is_main() ? b.dcast_granary() : nullptr;
          if (granary) {
              ++granaries;
              room += granary->freespace();
          }
      },
      BUILDING_GRANARY);
    return room;
}

void reference_governor_t::watch_storage() {
    if (!_rules.storage.days) {
        return;
    }
    for (int r = RESOURCES_MIN; r < RESOURCES_MAX; ++r) {
        int yards = 0;
        const int room = yard_room((e_resource)r, yards);
        const bool cramped = yards > 0 && room < _rules.storage.room && flows_in((e_resource)r);
        _yard_short_days[r] = cramped ? _yard_short_days[r] + 1 : 0;
    }
    bool food = false;
    for (int r = RESOURCES_FOOD_MIN; r < RESOURCES_FOODS_MAX; ++r) {
        food |= flows_in((e_resource)r);
    }
    int granaries = 0;
    const int room = granary_room(granaries);
    const bool cramped = granaries > 0 && room < _rules.storage.granary_room && food;
    _granary_short_days = cramped ? _granary_short_days + 1 : 0;
}

int reference_governor_t::nearest_yard(e_resource resource, tile2i tile) {
    int nearest = map_grid_width();
    buildings_valid_do(
      [&](building& b) {
          building_storage* storage = b.is_main() ? b.dcast_storage() : nullptr;
          if (
            storage && building_storage_get(storage->storage_id())->resource_state[resource] == STORAGE_STATE_ACCEPT) {
              nearest = std::min(nearest, calc_maximum_distance(b.tile, tile));
          }
      },
      BUILDING_STORAGE_YARD);
    return nearest;
}

tile2i reference_governor_t::storage_center(e_resource resource) {
    tile2i center = tile2i::invalid;
    int farthest = -1;
    buildings_valid_do([&](building& b) {
        if (!b.is_main() || b.output.resource != resource) {
            return;
        }
        const int distance = nearest_yard(resource, b.tile);
        if (distance > farthest) {
            farthest = distance;
            center = b.tile;
        }
    });
    if (center.valid()) {
        return center;
    }
    return sea_trade(resource) && !_docks.empty() ? main_dock() : city_center();
}

void reference_governor_t::check_storage(reference_playthrough_t& ref) {
    if (!_rules.storage.days) {
        return;
    }
    for (int r = RESOURCES_MIN; r < RESOURCES_MAX; ++r) {
        if (_yard_short_days[r] < _rules.storage.days) {
            continue;
        }
        if (!affordable(BUILDING_STORAGE_YARD, _rules.storage.funds)) {
            return;
        }
        const e_resource resource = (e_resource)r;
        int yards = 0;
        const int room = yard_room(resource, yards);
        const tile2i center = storage_center(resource);
        governor_journal().why({{"resource", resource_name(resource).c_str()}, {"room", room}, {"yards", yards}});
        const int bid = place_works(ref, BUILDING_STORAGE_YARD, center);
        if (bid) {
            ref.accept_only(bid, resource);
        }
        _yard_short_days[r] = 0;
        report(ref, "storage", "%s yard for %s room=%d yards=%d near %d,%d", bid ? "added" : "no_site",
          resource_name(resource).c_str(), room, yards, center.x(), center.y());
        return;
    }
    const tile2i homes = governor_care_t::housing_center();
    if (_day < _next_granary_day || !homes.valid() || !affordable(BUILDING_GRANARY, _rules.storage.funds)) {
        return;
    }
    const tile2i market = far_market();
    if (_granary_short_days < _rules.storage.days && !market.valid()) {
        return;
    }
    int granaries = 0;
    const int room = granary_room(granaries);
    const tile2i center = market.valid()       ? market
                          : _rules.town.radius ? city_center()
                                               : governor_site_t(_rules.site).granary_site(homes);
    _granary_short_days = 0;
    report(ref, "storage", "granary room=%d granaries=%d near %d,%d", room, granaries, center.x(), center.y());
    governor_journal().why({{"room", room}, {"granaries", granaries}});
    if (!_rules.town.radius) {
        build_site(ref, BUILDING_GRANARY, center, _rules.place_radius, _next_granary_day, 1);
        return;
    }
    const placement_t wish{BUILDING_GRANARY, center, _rules.town.radius, _rules.town.link, _rules.town.link_cost};
    const bool placed = place_linked(ref, wish) > 0;
    _next_granary_day = _day + (placed ? 1 : _rules.town.retry_days);
    if (!placed) {
        refuse(ref, "storage", BUILDING_GRANARY);
    }
}

tile2i reference_governor_t::far_market() const {
    if (!_rules.storage.reach) {
        return tile2i::invalid;
    }
    std::vector<tile2i> granaries;
    buildings_valid_do(
      [&](building& b) {
          if (b.is_main()) {
              granaries.push_back(b.tile);
          }
      },
      BUILDING_GRANARY);
    tile2i far = tile2i::invalid;
    if (granaries.empty()) {
        return far;
    }
    buildings_valid_do(
      [&](building& b) {
          const bool served = std::any_of(granaries.begin(), granaries.end(),
            [&](tile2i granary) { return calc_maximum_distance(granary, b.tile) <= _rules.storage.reach; });
          if (!far.valid() && b.is_main() && b.num_workers > 0 && !served) {
              far = b.tile;
          }
      },
      BUILDING_BAZAAR);
    return far;
}
