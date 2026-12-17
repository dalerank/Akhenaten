#include "game/reference_governor.h"

#include "building/building_static_params.h"
#include "building/monuments.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_finance.h"
#include "city/city_population.h"
#include "city/city_resource.h"
#include "city/city_resource_handle.h"
#include "empire/empire.h"
#include "empire/empire_city.h"
#include "game/reference_playthrough.h"
#include "scenario/request.h"

#include <algorithm>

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

bool reference_governor_t::supply(reference_playthrough_t& ref, e_resource resource, int stock, int yards) {
    city_resource_handle handle{resource};
    if (handle.trade_status() != TRADE_STATUS_IMPORT) {
        if (!trade_in(ref, "import", resource, stock)) {
            return false;
        }
        _supplies.push_back(resource);
        report(ref, "supply", "import %s stock=%d funds=%d", resource_name(resource).c_str(), stock,
          city_finance().treasury());
    }
    if (affordable(BUILDING_STORAGE_YARD, _rules.supply.funds)) {
        build_yard(ref, resource, city_center(), yards);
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

void reference_governor_t::supply_monument(reference_playthrough_t& ref) {
    if (!_rules.supply.monument_stock) {
        return;
    }
    building* site = nullptr;
    buildings_valid_do([&](building& b) {
        building_monument* monument = b.dcast_monument();
        if (!site && monument && b.main() == &b && monument->is_unfinished()) {
            site = &b;
        }
    });
    if (!site) {
        return;
    }
    for (int r = RESOURCES_MIN; r < RESOURCES_MAX && !ref.built_today(); ++r) {
        const e_resource resource = (e_resource)r;
        if (monument_missing(resource) <= 0 || governor_trade_t::producers(resource) || !sold_to_us(resource)) {
            continue;
        }
        city_resource_handle handle{resource};
        if (city_finance().treasury() < _rules.supply.monument_pause_below) {
            stop_import(resource);
            continue;
        }
        if (handle.trade_status() != TRADE_STATUS_IMPORT || handle.trading_amount() < _rules.supply.monument_stock) {
            trade_in(ref, "import", resource, _rules.supply.monument_stock);
            report(ref, "supply", "monument %s stock=%d missing=%d", resource_name(resource).c_str(),
              _rules.supply.monument_stock, monument_missing(resource));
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
        const int yards = i < foods ? _rules.supply.food_yards : i < requested ? 1 : _rules.supply.goods_yards;
        supply(ref, needed[i], stock, yards);
    }
    svector<e_resource, 16> kept;
    for (const e_resource resource : _supplies) {
        const bool plenty
          = !resource_is_food(resource) || !rich || city_resource().food_supply_months > 2 * _rules.supply.food_months;
        if (std::find(needed.begin(), needed.end(), resource) == needed.end() && plenty) {
            stop_import(resource);
            report(ref, "supply", "stop %s funds=%d", resource_name(resource).c_str(), city_finance().treasury());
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
