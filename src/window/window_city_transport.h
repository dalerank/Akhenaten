#pragma once

#include "input/hotkey_bindings.h"
#include "window/window_city_mode.h"

void window_city_transport_show(int transport_figure_id, e_transport_pick_mode mode);
int window_city_transport_selected_ship();
void window_city_transport_order(e_hotkey_action action, bool from_info);
