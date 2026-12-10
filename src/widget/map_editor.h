#ifndef WIDGET_MAP_EDITOR_H
#define WIDGET_MAP_EDITOR_H

#include "input/hotkey.h"

void widget_map_editor_draw(void);

void widget_map_editor_handle_input(const hotkeys* h);

void widget_map_editor_clear_current_tile(void);

#endif // WIDGET_MAP_EDITOR_H
