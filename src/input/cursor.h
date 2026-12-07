#pragma once

#include "graphics/color.h"
#include "graphics/window.h"

enum cursor_shape {
    CURSOR_ARROW = 0,
    CURSOR_SHOVEL = 1,
    CURSOR_SWORD = 2,
    CURSOR_MAX,
};

enum cursor_scale {
    CURSOR_SCALE_1 = 0,
    CURSOR_SCALE_1_5 = 1,
    CURSOR_SCALE_2 = 2,
    CURSOR_SCALE_MAX,
};

struct cursor {
    int hotspot_x;
    int hotspot_y;
    int width;
    int height;
    const char* data;
};

const cursor* input_cursor_data(cursor_shape cursor_id, cursor_scale scale);
color input_cursor_color(char symbol);
int input_cursor_generation();
void mouse_set_cursor(int cursor_id);

void input_cursor_update(xstring window);
