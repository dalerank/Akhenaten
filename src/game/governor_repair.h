#pragma once

#include "building/building_type.h"
#include "core/config_reflect.h"
#include "core/point.h"
#include "game/resource.h"

struct governor_repair_rules_t {
    int days;
    int credit;
    int tries;
};
ANK_CONFIG_STRUCT(governor_repair_rules_t, days, credit, tries)

struct governor_asset_t {
    tile2i tile;
    e_building_type type;
    int tries;
    e_resource good;
};
