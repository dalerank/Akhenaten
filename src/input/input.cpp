#include "input.h"

#include "graphics/elements/ui_imgui.h"
#include "input/hotkey.h"
#include "input/mouse.h"
#include "js/js_game.h"

bool input_go_back_requested(const mouse*, const hotkeys* h) {
    using input::mouse_button;
    return (input::released(mouse_button::right) && !input::taken_by_ui(mouse_button::right)) || h->escape_pressed;
}

bool __input_go_back_requested() {
    return input_go_back_requested(&mouse::get(), &hotkey_state());
}
ANK_FUNCTION(__input_go_back_requested)

vec2i input::mouse_pos() {
    return ui::imgui_mouse_pos();
}

vec2i input::mouse_delta() {
    return ui::imgui_mouse_delta();
}

bool input::mouse_inside() {
    return ui::imgui_mouse_valid();
}

bool input::down(mouse_button button) {
    return ui::imgui_mouse_button((int)button).down;
}

bool input::pressed(mouse_button button) {
    return ui::imgui_mouse_button((int)button).pressed;
}

bool input::released(mouse_button button) {
    return ui::imgui_mouse_button((int)button).released;
}

bool input::dragged(mouse_button button) {
    const float range = (float)touch_config().not_moving_range;
    return ui::imgui_mouse_button((int)button).drag_distance_sqr > range * range;
}

bool input::double_clicked(mouse_button button) {
    return ui::imgui_mouse_button((int)button).double_clicked;
}

bool input::taken_by_ui(mouse_button button) {
    return ui::imgui_mouse_button((int)button).taken_by_ui;
}

bool input::clicked(mouse_button button) {
    return released(button) && !dragged(button);
}

e_scroll input::wheel() {
    const float wheel = ui::imgui_mouse_wheel();
    return wheel > 0.0f ? SCROLL_UP : (wheel < 0.0f ? SCROLL_DOWN : SCROLL_NONE);
}

bool input::is_touch() {
    const touch_input_t& touch = touch_input();
    return touch.get_mode() == e_touch_mode::original && touch.earliest()->in_use;
}
