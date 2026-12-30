#pragma once

#include "building/building_type.h"
#include "core/config_reflect.h"
#include "core/svector.h"
#include "game/resource.h"

#include <vector>

struct empire_city;

struct governor_home_good_t {
    e_resource resource;
    int people;
    int every;
};
ANK_CONFIG_STRUCT(governor_home_good_t, resource, people, every)

struct governor_stock_goal_t {
    e_resource resource;
    int amount;
};
ANK_CONFIG_STRUCT(governor_stock_goal_t, resource, amount)

struct governor_harvest_rules_t {
    int walk_cost;
    int reach;
    int radius;
};
ANK_CONFIG_STRUCT(governor_harvest_rules_t, walk_cost, reach, radius)

struct governor_export_rules_t {
    int horizon;
    int credit;
    int payback;
    int settle_months;
    int months;
    int waiting;
    int staffed;
    int pile;
    int idle;
};
ANK_CONFIG_STRUCT(governor_export_rules_t, horizon, credit, payback, settle_months, months, waiting, staffed, pile,
  idle)

struct governor_trade_rules_t {
    int people;
    int unemployment;
    int max_unfilled;
    int funds;
    int horizon;
    int days;
    int retry_days;
    int import_stock;
    int import_months;
    int home_stock;
    int home_plenty;
    int sell_stock;
    int wait_empire;
    int feed_exports;
    int goal_funds;
    int goals_first;
    int export_capacity;
    int opening_margin;
    int radius;
    int source_radius;
    int sail_tiles;
    int opening_reserve;
    int save_people;
    int rich_funds;
    int guard_radius;
    int guard_funds;
    int docks;
    int dock_wait;
    int dock_room;
    svector<governor_home_good_t, 8> home;
    svector<governor_stock_goal_t, 4> goals;
    governor_harvest_rules_t harvest;
    governor_export_rules_t exports;
};
ANK_CONFIG_STRUCT(governor_trade_rules_t, people, unemployment, max_unfilled, funds, horizon, days, retry_days,
  import_stock, import_months, home_stock, home_plenty, sell_stock, wait_empire, feed_exports, goal_funds, goals_first,
  export_capacity, opening_margin, radius, source_radius, sail_tiles, opening_reserve, save_people, rich_funds,
  guard_radius, guard_funds, docks, dock_wait, dock_room, home, goals, harvest, exports)

struct governor_chain_t {
    e_building_type producer = BUILDING_NONE;
    e_resource product = RESOURCE_NONE;
    e_resource raw = RESOURCE_NONE;
    int buyer = 0;
    int seller = 0;
    int income = 0;
    int opening = 0;
    bool feeds = false;
    bool exports = false;
};

class governor_trade_t {
public:
    explicit governor_trade_t(const governor_trade_rules_t& rules) : _rules(rules) {}

    bool wants_jobs() const;
    static bool rescue_ahead();
    bool wants_home_good(e_resource resource) const;
    bool plenty(e_resource resource) const;
    bool only_for_home(const governor_chain_t& chain) const;
    std::vector<governor_chain_t> chains() const;
    e_resource missing_home_good() const;
    bool supplied(const governor_chain_t& chain) const;
    int seller(e_resource resource) const { return best_partner(resource, false); }
    int buyer(e_resource resource) const { return best_partner(resource, true); }
    int yearly_use(e_resource resource) const;
    bool usable(const empire_city& city) const;

    static int yearly_output(e_building_type type);
    static int producers(e_resource resource);
    static int export_room(e_resource resource);
    int raw_stock(const governor_chain_t& chain) const;
    static e_building_type producer_of(e_resource resource);

private:
    int best_partner(e_resource resource, bool buys) const;
    int partner_room(e_resource resource, bool buys) const;

    const governor_trade_rules_t& _rules;
};
