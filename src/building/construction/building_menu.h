#pragma once

#include "building/building_type.h"

struct building_menu_t {
    bool enabled[BUILDING_MAX] = {};
    bool hidden[BUILDING_MAX] = {};
    e_building_type opened = BUILDING_MENU_VACANT_HOUSE;
    e_building_type requested = BUILDING_MENU_VACANT_HOUSE;

    void clear();
};

building_menu_t& building_menu();
