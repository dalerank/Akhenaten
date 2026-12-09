#pragma once

#include "grid/point.h"
#include "input/hotkey_bindings.h"

bool window_city_warship_select_at(tile2i tile);
bool window_city_warship_click(int warship_figure_id, tile2i tile);
void window_city_warship_order(e_hotkey_action action, bool from_info);
