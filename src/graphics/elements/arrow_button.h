#pragma once

#include "input/mouse.h"
#include "core/delegate.h"
#include "core/system_time.h"

#include "generic_button.h"

struct arrow_button {
    int x;
    int y;
    int image_id;
    int wsize;
    int state;
    bool allow_repeat = true;
    bool was_clicked = false;
    xstring _tooltip;
    bool scroll_repeat = false;
    int hsize = 0;

    inline vec2i pos() const { return { x, y }; }
    inline vec2i size() const { return {wsize, hsize ? hsize : wsize}; }

    bool clicked() {
        const bool c = was_clicked;
        was_clicked = false;
        return c;
    }
};

namespace ui {
    struct imgui_button_state;
}

bool arrow_button_fires(const arrow_button& button, const ui::imgui_button_state& state);

void arrow_buttons_draw(arrow_button* buttons, int num_buttons, bool tiny = false, vec2i base_offset = {0, 0});

inline void arrow_buttons_draw(arrow_button &button, bool tiny, vec2i base_offset = {0, 0}) {
    arrow_buttons_draw(&button, 1, tiny, base_offset);
}