#pragma once

#include "button.h"
#include "input/mouse.h"
#include "core/xstring.h"
#include "core/system_time.h"
#include "core/xfunction.h"

enum {
    IB_BUILD = 2,
    IB_NORMAL = 4,
    IB_SCROLL = 6,
    IB_OVERSEER = 8
};

struct image_button {
    int x;
    int y;
    int width;
    int height;
    short button_type;
    uint32_t image_collection;
    uint32_t image_group;
    int image_offset;
    int parameter1;
    int parameter2;
    bool enabled;
    // state
    char pressed;
    char floating;
    uint8_t hovered;
    time_millis pressed_since;
    bool was_clicked = false;
    bool was_rclicked = false;
    xstring _tooltip;

    bool take_click() {
        const bool c = was_clicked;
        was_clicked = false;
        return c;
    }

    bool take_rclick() {
        const bool c = was_rclicked;
        was_rclicked = false;
        return c;
    }

    image_button &tooltip(textid t);
    image_button &tooltip(const xstring &t);
    inline vec2i pos() const { return { x, y }; }
    inline vec2i size() const { return { width, height }; }
};
