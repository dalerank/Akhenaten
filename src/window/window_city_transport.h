#pragma once

#include "core/point.h"
#include "input/hotkey_bindings.h"
#include "window/window_city_mode.h"

int window_city_transport_selected_ship();
int window_city_transport_embark_formation(tile2i tile);
int window_city_transport_at(tile2i tile);
city_order_t window_city_transport_order_at(int transport_figure_id, e_transport_pick_mode pick_mode, tile2i tile);
bool window_city_transport_click(int transport_figure_id, e_transport_pick_mode pick_mode, tile2i tile);
void window_city_transport_order(e_hotkey_action action, bool from_info);
