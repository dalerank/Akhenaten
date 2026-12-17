#include "game/governor_trade.h"

#include "building/building.h"
#include "building/building_static_params.h"
#include "city/city_advisors.h"
#include "city/buildings.h"
#include "city/city_buildings.h"
#include "city/city_finance.h"
#include "city/city_kingdome_relations.h"
#include "city/city_labor.h"
#include "city/city_population.h"
#include "city/city_resource.h"
#include "empire/empire.h"
#include "empire/trade_prices.h"
#include "game/simulation_time.h"
#include "scenario/scenario.h"

#include <algorithm>

static constexpr int LOAD = 100;
static constexpr int RAW_CYCLE = 200;
static constexpr int WORKSHOP_CYCLE = 400;
static constexpr int MONTHS_IN_YEAR = 12;

bool governor_trade_t::usable(const empire_city& city) const {
    return city.in_use && city.can_trade() && city.route_id > 0
           && (!_rules.wait_empire || city_advisors().is_empire_available() == AVAILABLE);
}

int governor_trade_t::yearly_output(e_building_type type) {
    const auto& params = building_static_params::get(type);
    const int cycle = params.input.resource != RESOURCE_NONE ? WORKSHOP_CYCLE : RAW_CYCLE;
    return (int)params.laborers.get() * simulation_time_t::days_in_month * MONTHS_IN_YEAR * LOAD / cycle;
}

int governor_trade_t::producers(e_resource resource) {
    int count = 0;
    buildings_valid_do([&](building& b) { count += b.is_main() && b.output.resource == resource; });
    return count;
}

e_building_type governor_trade_t::producer_of(e_resource resource) {
    e_building_type producer = BUILDING_NONE;
    building_static_params::for_each([&](const building_static_params& params) {
        if (producer == BUILDING_NONE && params.output.resource == resource && !params.flags.is_farm
            && scenario().building_allowed(params.type)) {
            producer = params.type;
        }
    });
    return producer;
}

bool governor_trade_t::wants_jobs() const {
    const auto& labor = city_labor();
    return _rules.people > 0 && city_population().current >= _rules.people
           && labor.workers_needed <= _rules.max_unfilled
           && (labor.unemployment_percentage >= _rules.unemployment
               || (_rules.rich_funds && city_finance().treasury() >= _rules.rich_funds && !rescue_ahead()));
}

bool governor_trade_t::rescue_ahead() {
    return scenario().rescue_loan() > 0 && city_kingdome().debt_state == e_debt_none;
}

bool governor_trade_t::wants_home_good(e_resource resource) const {
    for (const governor_home_good_t& good : _rules.home) {
        if (good.resource == resource) {
            return city_population().current >= good.people && !plenty(resource)
                   && producers(resource) < 1 + (city_population().current - good.people) / std::max(1, good.every);
        }
    }
    return false;
}

bool governor_trade_t::plenty(e_resource resource) const {
    return _rules.home_plenty && city_resource().yards_stored(resource) >= _rules.home_plenty;
}

bool governor_trade_t::only_for_home(const governor_chain_t& chain) const {
    bool only
      = chain.raw != RESOURCE_NONE && producer_of(chain.raw) == BUILDING_NONE && !best_partner(chain.product, true);
    buildings_valid_do([&](building& b) {
        only &= !b.is_main() || b.input.resource != chain.raw || b.output.resource == chain.product;
    });
    return only;
}

e_resource governor_trade_t::missing_home_good() const {
    for (const governor_home_good_t& good : _rules.home) {
        if (wants_home_good(good.resource) && producer_of(good.resource) != BUILDING_NONE) {
            return good.resource;
        }
    }
    return RESOURCE_NONE;
}

int governor_trade_t::best_partner(e_resource resource, bool buys) const {
    int best = 0;
    auto cities = empire().get_cities();
    for (int id = 1; id < (int)cities.size(); ++id) {
        const empire_city& city = cities[id];
        if (!usable(city) || !(buys ? city.buys_resource[resource] : city.sells_resource[resource])) {
            continue;
        }
        const int cost = city.is_open ? 0 : city.cost_to_open;
        if (!best || cost < (cities[best].is_open ? 0 : cities[best].cost_to_open)) {
            best = id;
        }
    }
    return best;
}

int governor_trade_t::partner_room(e_resource resource, bool buys) const {
    int room = 0;
    for (const empire_city& city : empire().get_cities()) {
        if (usable(city) && (buys ? city.buys_resource[resource] : city.sells_resource[resource])) {
            room += city.get_route().limit(resource);
        }
    }
    return room;
}

int governor_trade_t::export_room(e_resource resource) {
    int room = 0;
    for (const empire_city& city : empire().get_cities()) {
        if (city.in_use && city.can_trade() && city.route_id > 0 && city.buys_resource[resource]) {
            room += city.get_route().limit(resource);
        }
    }
    return room;
}

int governor_trade_t::yearly_use(e_resource resource) const {
    int use = 0;
    buildings_valid_do(
      [&](building& b) { use += b.is_main() && b.input.resource == resource ? yearly_output(b.type) : 0; });
    return use;
}

int governor_trade_t::raw_stock(const governor_chain_t& chain) const {
    const int yearly = yearly_use(chain.raw) + yearly_output(chain.producer);
    return std::max(_rules.import_stock, yearly * _rules.import_months / 12 / LOAD * LOAD);
}

bool governor_trade_t::supplied(const governor_chain_t& chain) const {
    if (chain.raw == RESOURCE_NONE) {
        return true;
    }
    if (chain.seller) {
        return partner_room(chain.raw, false) >= yearly_use(chain.raw) + yearly_output(chain.producer) / 2;
    }
    const e_building_type source = producer_of(chain.raw);
    return source != BUILDING_NONE
           && producers(chain.raw) * yearly_output(source) >= yearly_use(chain.raw) + yearly_output(chain.producer);
}

std::vector<governor_chain_t> governor_trade_t::chains() const {
    std::vector<governor_chain_t> found;
    const auto& prices = trade_prices();
    const auto cities = empire().get_cities();
    building_static_params::for_each([&](const building_static_params& params) {
        const e_resource product = params.output.resource;
        if (product == RESOURCE_NONE || params.flags.is_farm || resource_is_food(product)
            || params.input.resource_second != RESOURCE_NONE || !scenario().building_allowed(params.type)) {
            return;
        }
        governor_chain_t chain{params.type, product, params.input.resource};
        chain.buyer = best_partner(product, true);
        const bool home = wants_home_good(product);
        const int output = yearly_output(params.type);
        if (!home && (!chain.buyer || partner_room(product, true) < producers(product) * output + output / 2)) {
            return;
        }
        int margin = chain.buyer ? prices.sell(product) : prices.buy(product);
        if (chain.raw != RESOURCE_NONE) {
            chain.seller = producer_of(chain.raw) == BUILDING_NONE ? best_partner(chain.raw, false) : 0;
            margin -= chain.seller ? prices.buy(chain.raw) : prices.sell(chain.raw);
            if (!supplied(chain)) {
                const e_building_type source = chain.seller ? BUILDING_NONE : producer_of(chain.raw);
                if (_rules.feed_exports && chain.buyer && source != BUILDING_NONE) {
                    governor_chain_t feed{source, chain.raw};
                    feed.feeds = true;
                    feed.income = margin * output / LOAD;
                    found.push_back(feed);
                }
                return;
            }
        }
        chain.income = margin * output / LOAD;
        for (const int partner : {chain.buyer, chain.seller}) {
            chain.opening += partner && !cities[partner].is_open ? cities[partner].cost_to_open : 0;
        }
        chain.opening -= chain.buyer == chain.seller ? chain.opening / 2 : 0;
        found.push_back(chain);
    });
    std::stable_sort(found.begin(), found.end(), [&](const governor_chain_t& a, const governor_chain_t& b) {
        return a.income * _rules.horizon - a.opening > b.income * _rules.horizon - b.opening;
    });
    return found;
}
