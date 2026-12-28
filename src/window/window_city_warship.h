#pragma once

#include "core/point.h"
#include "input/hotkey_bindings.h"
#include "window/window_city_mode.h"

int window_city_warship_at(tile2i tile);
city_order_t window_city_warship_order_at(int warship_figure_id, tile2i tile);
bool window_city_warship_click(int warship_figure_id, tile2i tile);
void window_city_warship_order(e_hotkey_action action, bool from_info);
