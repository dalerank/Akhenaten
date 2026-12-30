#pragma once

#include "building/building_type.h"
#include "core/config_reflect.h"
#include "core/svector.h"

struct governor_army_rules_t {
    int lead_months;
    int strength;
    int funds;
    int radius;
    int reach;
    int days;
    int retry_days;
    int clearance;
    int link;
    int link_cost;
    int weapons;
    svector<e_building_type, 4> forts;
};
ANK_CONFIG_STRUCT(governor_army_rules_t, lead_months, strength, funds, radius, reach, days, retry_days, clearance, link,
  link_cost, weapons, forts)

struct governor_threat_t {
    int invasion_id;
    int due;
    int amount;
    int route;
};
