#pragma once

#include "core/vec2i.h"
#include "input/touch.h"

struct mouse;
struct hotkeys;

bool input_go_back_requested(const mouse* m, const hotkeys* h);

namespace input {
    enum class mouse_button { left = 0, right = 1, middle = 2 };

    vec2i mouse_pos();
    vec2i mouse_delta();
    bool mouse_inside();
    bool down(mouse_button button);
    bool pressed(mouse_button button);
    bool released(mouse_button button);
    bool clicked(mouse_button button);
    bool dragged(mouse_button button);
    bool double_clicked(mouse_button button);
    bool taken_by_ui(mouse_button button);
    e_scroll wheel();
    bool is_touch();
} // namespace input
