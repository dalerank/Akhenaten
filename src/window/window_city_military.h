#pragma once

#include "core/point.h"
#include "input/hotkey_bindings.h"
#include "window/window_city_mode.h"

int window_city_military_at(tile2i tile);
city_order_t window_city_military_order_at(int formation_id, tile2i tile);
bool window_city_military_click(int formation_id, tile2i tile);
void window_city_military_order(e_hotkey_action action, bool from_info);
