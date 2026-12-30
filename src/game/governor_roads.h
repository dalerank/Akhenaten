#pragma once

#include "core/config_reflect.h"

struct governor_roads_rules_t {
    int days;
    int gain;
    int funds;
};
ANK_CONFIG_STRUCT(governor_roads_rules_t, days, gain, funds)
