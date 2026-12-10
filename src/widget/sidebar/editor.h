#pragma once

#include "input/mouse.h"

void widget_sidebar_editor_draw_background(void);

void widget_sidebar_editor_draw_foreground(void);
void widget_sidebar_editor_buttons(int interactive_count);

int widget_sidebar_editor_handle_mouse(const mouse* m);
