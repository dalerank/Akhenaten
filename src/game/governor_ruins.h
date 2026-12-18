#pragma once

#include "core/archive.h"

struct governor_ruins_rules_t {
    int days;
    int funds;
    int radius;
    int tiles;
};
ANK_CONFIG_STRUCT(governor_ruins_rules_t, days, funds, radius, tiles)
