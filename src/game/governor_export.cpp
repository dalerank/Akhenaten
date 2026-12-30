#include "game/governor_export.h"

#include "building/building.h"
#include "building/building_industry.h"
#include "building/building_static_params.h"
#include "city/city_buildings.h"
#include "city/city_finance.h"
#include "city/city_labor.h"
#include "city/city_resource.h"
#include "empire/empire.h"
#include "empire/trade_prices.h"
#include "scenario/scenario.h"

#include <algorithm>

static constexpr int LOAD = 100;
static constexpr int PERCENT = 100;
static constexpr int WAGE_PEOPLE = 10;
static constexpr int WAITING_DAYS = 32;
static constexpr int SOLD_OUT = 95;

const e_export_narrow_tokens_t e_export_narrow_tokens;

void governor_exports_t::reset() {
    _made = {};
    _months = {};
    _waiting = {};
    _month = 0;
}

void governor_exports_t::note_day() {
    std::array<int, RESOURCES_MAX> makers = {};
    std::array<int, RESOURCES_MAX> idle = {};
    buildings_valid_do([&](building& b) {
        const building_industry* maker = b.is_main() && b.num_workers > 0 ? b.dcast_industry() : nullptr;
        if (maker && b.input.resource != RESOURCE_NONE && b.output.resource != RESOURCE_NONE) {
            makers[b.output.resource] += 1;
            idle[b.output.resource] += !maker->has_inputs();
        }
    });
    for (int r = RESOURCES_MIN; r < RESOURCES_MAX; ++r) {
        const int now = makers[r] ? idle[r] * PERCENT * WAITING_DAYS / makers[r] : 0;
        _waiting[r] += (now - _waiting[r]) / WAITING_DAYS;
    }
}

void governor_exports_t::note_month() {
    _month = (_month + 1) % MONTHS;
    for (int r = RESOURCES_MIN; r < RESOURCES_MAX; ++r) {
        _made[r][_month] = city_resource().res_last_month.produced[(e_resource)r];
        _months[r] += 1;
    }
}

int governor_exports_t::yearly_made(e_resource resource, int months) const {
    int made = 0;
    for (int i = 0; i < months; ++i) {
        made += _made[resource][(_month + MONTHS - i) % MONTHS];
    }
    return made * MONTHS / months;
}

governor_exports_t::crew_t governor_exports_t::crew(e_resource product) {
    crew_t crew;
    buildings_valid_do([&](building& b) {
        if (b.is_main() && product != RESOURCE_NONE && b.output.resource == product) {
            crew.count += 1;
            crew.workers += b.num_workers;
            crew.jobs += b.max_workers;
        }
    });
    return crew;
}

int governor_exports_t::wage_bill(int workers) {
    return workers * city_finance().wages / WAGE_PEOPLE;
}

bool governor_exports_t::judge(governor_export_t& plan, const governor_export_rules_t& rules,
  const governor_trade_t& trade) const {
    const governor_chain_t& chain = plan.link;
    const int output = governor_trade_t::yearly_output(chain.producer);
    const crew_t makers = crew(chain.product);
    const crew_t sources = crew(chain.raw);
    const e_building_type source
      = chain.raw != RESOURCE_NONE && !chain.seller ? governor_trade_t::producer_of(chain.raw) : BUILDING_NONE;
    const int source_output = source != BUILDING_NONE ? governor_trade_t::yearly_output(source) : 0;
    const int paper = makers.count * output;
    const int raw_left = source_output ? sources.count * source_output - (trade.yearly_use(chain.raw) - paper) : paper;
    const int months = std::min(_months[plan.good], MONTHS);
    const bool measured = months >= std::max(1, rules.months);
    plan.forecast = measured ? yearly_made(plan.good, months) : std::min(paper, raw_left);

    int open_quota = 0;
    int closed_quota = 0;
    int cost = 0;
    const auto cities = empire().get_cities();
    for (int id = 1; id < (int)cities.size(); ++id) {
        const empire_city& city = cities[id];
        if (!city.in_use || !city.can_trade() || city.route_id <= 0 || !city.buys_resource[plan.good]) {
            continue;
        }
        const int limit = city.get_route().limit(plan.good);
        if (city.is_open) {
            open_quota += limit;
            plan.sold += city.get_route().traded(plan.good);
        } else if (!closed_quota || city.cost_to_open * closed_quota < cost * limit) {
            closed_quota = limit;
            cost = city.cost_to_open;
            plan.city = id;
        }
    }
    if (!open_quota && !closed_quota) {
        return false;
    }

    const auto& prices = trade_prices();
    const int margin = prices.sell(plan.good) - (chain.seller ? prices.buy(chain.raw) : 0);
    plan.stock = city_resource().yards_stored(plan.good);
    const bool full = plan.forecast * PERCENT >= open_quota * SOLD_OUT;
    const bool opens = closed_quota && full && (plan.stock >= LOAD || plan.forecast > open_quota + output);
    if (opens) {
        plan.narrow = e_export_narrow_route;
        plan.quota = closed_quota;
        plan.income = std::min(closed_quota, plan.forecast - open_quota + plan.stock) * margin / LOAD;
        plan.investment = cost;
        return trade.usable(cities[plan.city]);
    }
    plan.city = 0;
    plan.quota = open_quota ? open_quota : closed_quota;
    const int missing = plan.quota - plan.forecast;
    if (missing * PERCENT <= plan.quota * (PERCENT - SOLD_OUT)) {
        return false;
    }
    const int more_makers = (missing + output - 1) / output;
    const int more_sources
      = source_output ? std::max(0, (paper + missing - raw_left + source_output - 1) / source_output) : 0;
    const auto& maker_params = building_static_params::get(chain.producer);
    int workers = more_makers * maker_params.laborers.get();
    plan.investment = more_makers * maker_params.get_cost() + (open_quota ? 0 : cost);
    if (source_output) {
        workers += more_sources * building_static_params::get(source).laborers.get();
        plan.investment += more_sources * building_static_params::get(source).get_cost();
    }
    plan.income = missing * margin / LOAD - wage_bill(workers);

    const bool grown = paper >= plan.quota;
    if (open_quota && plan.stock * PERCENT >= open_quota * rules.pile) {
        plan.narrow = e_export_narrow_sales;
    } else if ((makers.workers + sources.workers) * PERCENT < (makers.jobs + sources.jobs) * rules.staffed) {
        plan.narrow = e_export_narrow_staff;
    } else if (source_output
               && (raw_left < std::min(paper + output, plan.quota)
                   || (grown && _waiting[plan.good] >= rules.waiting * WAITING_DAYS))) {
        plan.narrow = e_export_narrow_raw;
        plan.link = {source, chain.raw};
        plan.link.feeds = true;
    } else {
        plan.narrow = e_export_narrow_makers;
    }
    plan.link.exports = true;
    return !grown || city_labor().unemployment_percentage >= rules.idle;
}

std::vector<governor_export_t> governor_exports_t::plans(const governor_export_rules_t& rules,
  const governor_trade_t& trade) const {
    std::vector<governor_export_t> found;
    if (!rules.horizon) {
        return found;
    }
    building_static_params::for_each([&](const building_static_params& params) {
        const e_resource good = params.output.resource;
        if (good == RESOURCE_NONE || params.flags.is_farm || resource_is_food(good)
            || params.input.resource_second != RESOURCE_NONE || governor_trade_t::producer_of(good) != params.type) {
            return;
        }
        governor_export_t plan;
        plan.good = good;
        plan.link = {params.type, good, params.input.resource};
        if (plan.link.raw != RESOURCE_NONE && governor_trade_t::producer_of(plan.link.raw) == BUILDING_NONE) {
            plan.link.seller = trade.seller(plan.link.raw);
            if (!plan.link.seller) {
                return;
            }
        }
        if (judge(plan, rules, trade) && plan.income > 0 && plan.income * rules.horizon > plan.investment) {
            found.push_back(plan);
        }
    });
    std::stable_sort(found.begin(), found.end(), [&](const governor_export_t& a, const governor_export_t& b) {
        return a.income * rules.horizon - a.investment > b.income * rules.horizon - b.investment;
    });
    return found;
}
