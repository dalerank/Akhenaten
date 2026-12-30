#pragma once

#include "core/config_reflect.h"

struct governor_ruins_rules_t {
    int days;
    int funds;
    int radius;
    int tiles;
};
ANK_CONFIG_STRUCT(governor_ruins_rules_t, days, funds, radius, tiles)
