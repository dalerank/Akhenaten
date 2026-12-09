#pragma once

#include "grid/point.h"
#include "input/hotkey_bindings.h"

bool window_city_military_select_at(tile2i tile);
bool window_city_military_click(int formation_id, tile2i tile);
void window_city_military_order(e_hotkey_action action, bool from_info);
