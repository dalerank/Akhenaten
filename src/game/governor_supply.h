#pragma once

#include "core/config_reflect.h"

struct governor_supply_rules_t {
    int people;
    int food_months;
    int food_stock;
    int funds;
    int days;
    int goods_stock;
    int goods_funds;
    int open_funds;
    int goods_unmade;
    int monument_stock;
    int monument_pause_below;
    int monument_reserve;
};
ANK_CONFIG_STRUCT(governor_supply_rules_t, people, food_months, food_stock, funds, days, goods_stock, goods_funds,
  open_funds, goods_unmade, monument_stock, monument_pause_below, monument_reserve)

struct governor_storage_rules_t {
    int days;
    int room;
    int granary_room;
    int reach;
    int funds;
};
ANK_CONFIG_STRUCT(governor_storage_rules_t, days, room, granary_room, reach, funds)
