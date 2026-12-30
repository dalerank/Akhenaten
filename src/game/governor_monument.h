#pragma once

#include "building/building_type.h"
#include "core/config_reflect.h"
#include "core/svector.h"

struct governor_monument_crew_t {
    e_building_type building;
    int count;
    int people;
};
ANK_CONFIG_STRUCT(governor_monument_crew_t, building, count, people)

struct governor_monument_rules_t {
    int people;
    int funds;
    int open_funds;
    int days;
    int retry_days;
    int radius;
    int crew_radius;
    int link;
    int link_cost;
    svector<e_building_type, 4> types;
    svector<governor_monument_crew_t, 4> crew;
};
ANK_CONFIG_STRUCT(governor_monument_rules_t, people, funds, open_funds, days, retry_days, radius, crew_radius, link,
  link_cost, types, crew)
