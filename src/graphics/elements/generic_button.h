#pragma once

#include "core/xstring.h"
#include "input/mouse.h"
#include "graphics/text.h"
#include "graphics/elements/button.h"
#include "core/xfunction.h"

#include <vector>
#include <functional>

struct generic_button {
    int x;
    int y;
    int width;
    int height;
    int parameter1 = 0;
    int parameter2 = 0;

    xstring _tooltip;
    bool hovered = false;
    bool was_clicked = false;
    bool was_rclicked = false;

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

    bool clicked() {
        if (!take_click()) {
            return false;
        }
        mouse::ref().left.went_up = false;
        return true;
    }

    bool rclicked() {
        if (!take_rclick()) {
            return false;
        }
        mouse::ref().right.went_up = false;
        return true;
    }
    rect clip = { {0, 0}, {0, 0} };

    inline vec2i pos() const { return {x, y}; }
    inline vec2i size() const { return {width, height}; }

    generic_button &tooltip(textid t);
    generic_button &tooltip(const xstring &t);
    generic_button &tooltip(const std::initializer_list<int> &t);
};
