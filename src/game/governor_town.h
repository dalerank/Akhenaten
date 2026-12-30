#pragma once

#include "building/building_type.h"
#include "core/config_reflect.h"
#include "core/point.h"
#include "core/svector.h"
#include "core/xstring.h"
#include "game/governor_monument.h"

struct governor_town_service_t {
    e_building_type building;
    int god;
    int people;
    int every;
    int funds;
    int after_goals;
};
ANK_CONFIG_STRUCT(governor_town_service_t, building, god, people, every, funds, after_goals)

struct governor_shed_rules_t {
    int unemployment;
    int patience;
    int days;
    int people;
    int level;
    int reach;
    int neighbours;
};
ANK_CONFIG_STRUCT(governor_shed_rules_t, unemployment, patience, days, people, level, reach, neighbours)

struct governor_town_rules_t {
    int open_people;
    int open_funds;
    int idle_people;
    int max_unemployment;
    int idle_funds;
    int idle_unemployment;
    int push_unemployment;
    int count_newcomers;
    int lot_funds;
    int rescue_first;
    int radius;
    int link;
    int link_cost;
    int max_sealed;
    int seal_detour;
    int guard_passages;
    int lane_step;
    int retry_days;
    int hamlet_days;
    int hamlet_people;
    int hamlet_lots;
    int hamlet_radius;
    int hamlet_rebuild_days;
    governor_monument_rules_t monument;
    governor_shed_rules_t shed;
    svector<governor_town_service_t, 32> services;
};
ANK_CONFIG_STRUCT(governor_town_rules_t, open_people, open_funds, idle_people, max_unemployment, idle_funds,
  idle_unemployment, push_unemployment, count_newcomers, lot_funds, rescue_first, radius, link, link_cost, max_sealed,
  seal_detour, guard_passages, lane_step, retry_days, hamlet_days, hamlet_people, hamlet_lots, hamlet_radius,
  hamlet_rebuild_days, monument, shed, services)

struct governor_workforce_rules_t {
    int unstaffed_days;
    int reach;
    int house_radius;
    int route_lots;
    int retry_days;
    int prefer_housed;
    int unreachable;
};
ANK_CONFIG_STRUCT(governor_workforce_rules_t, unstaffed_days, reach, house_radius, route_lots, retry_days,
  prefer_housed, unreachable)

struct governor_mood_rules_t {
    int low;
    int high;
    int days;
    int tax_step;
    int tax_floor;
    int tax_ceiling;
    int wages_over;
    int short_funds;
    int jobs_days;
    int tax_dwell;
};
ANK_CONFIG_STRUCT(governor_mood_rules_t, low, high, days, tax_step, tax_floor, tax_ceiling, wages_over, short_funds,
  jobs_days, tax_dwell)

struct governor_farming_rules_t {
    int farm_people;
    int people_ahead;
    int max_farms;
    int camp_farms;
    int camp_radius;
    int link;
    int link_cost;
    int days;
    int funds;
    svector<e_building_type, 8> farms;
    svector<int, 8> shares;
};
ANK_CONFIG_STRUCT(governor_farming_rules_t, farm_people, people_ahead, max_farms, camp_farms, camp_radius, link,
  link_cost, days, funds, farms, shares)

class governor_farming_t {
public:
    explicit governor_farming_t(const governor_farming_rules_t& rules) : _rules(rules) {}

    int farms() const;
    e_building_type next_farm() const;
    bool wants_farm() const;
    bool wants_camp() const;
    static bool arable(tile2i tile, int size);
    static int fertility(tile2i tile);
    static tile2i farmland_center(const svector<e_building_type, 8>& farms);

private:
    const governor_farming_rules_t& _rules;
};
