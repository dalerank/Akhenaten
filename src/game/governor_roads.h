#pragma once

#include "core/archive.h"

struct governor_roads_rules_t {
    int days;
    int gain;
    int funds;
};
ANK_CONFIG_STRUCT(governor_roads_rules_t, days, gain, funds)
