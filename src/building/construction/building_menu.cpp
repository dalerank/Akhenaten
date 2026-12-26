#include "building/construction/building_menu.h"

#include <algorithm>
#include <iterator>

static building_menu_t g_building_menu;

building_menu_t& building_menu() {
    return g_building_menu;
}

void building_menu_t::clear() {
    std::fill(std::begin(enabled), std::end(enabled), false);
    std::fill(std::begin(hidden), std::end(hidden), false);
}
