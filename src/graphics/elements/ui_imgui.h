#pragma once

#include "core/vec2i.h"

#include <cstddef>
#include <cstdint>

namespace ui {

    enum class imgui_press { left_right_on_release, left_on_release, left_on_click };

    struct imgui_button_state {
        uint32_t id = 0;
        bool hovered = false;
        bool held = false;
        bool left_pressed = false;
        bool right_pressed = false;
        float down_ms = -1.0f;
        float down_prev_ms = -1.0f;
    };

    struct imgui_mouse_button_state {
        bool down = false;
        bool pressed = false;
        bool released = false;
        bool double_clicked = false;
        bool taken_by_ui = false;
        float drag_distance_sqr = 0.0f;
    };

    struct imgui_debug_windows_t {
        bool metrics = false;
        bool id_stack = false;
        bool debug_log = false;
    };

    imgui_debug_windows_t& imgui_debug_windows();
    void imgui_frame_begin();
    void imgui_frame_end();
    bool imgui_record_begin();
    void imgui_record_end();
    void imgui_end_pass();
    void imgui_discard_pass();
    size_t imgui_command_mark();
    void imgui_move_commands_below(size_t from, size_t below);
    void imgui_shutdown();
    uint32_t imgui_item_add(int kind, vec2i pos, vec2i size);
    void imgui_push_id_scope(const char* key);
    void imgui_pop_id_scope();
    imgui_button_state imgui_button(int kind, vec2i pos, vec2i size, ::rect clip, imgui_press press);
    imgui_button_state imgui_text_field(int kind, vec2i pos, vec2i size, ::rect clip, const uint8_t* text);
    bool imgui_text_field_focused();
    int imgui_input_char(int index);
    int imgui_list_scroll_keys(int page_lines);
    float imgui_take_wheel(::rect area);
    vec2i imgui_mouse_pos();
    bool imgui_double_clicked();
    bool imgui_mouse_released();
    bool imgui_ui_has_mouse();
    bool imgui_key_pressed(int key, bool repeat);
    bool imgui_key_released(int key);
    int imgui_key_mods();
    bool imgui_hovering_rect(vec2i pos, vec2i size);
    imgui_mouse_button_state imgui_mouse_button(int button);
    vec2i imgui_mouse_delta();
    float imgui_mouse_wheel();
    bool imgui_mouse_valid();
    bool imgui_mouse_down();
    uint32_t imgui_window_begin(const char* name, bool inputs);
    uint32_t imgui_hud_window_begin(const char* name, bool inputs, vec2i pos, vec2i size);
    bool imgui_world_item(const char* name);
    uint32_t imgui_passive_window_begin();
    void imgui_window_end(uint32_t id);
    uint32_t imgui_window_id(const char* name);
    uint32_t imgui_current_window();
    void imgui_io_mouse_pos(vec2i p, bool touch = false);
    void imgui_io_mouse_leave(bool touch = false);
    void imgui_io_mouse_button(int button, bool down, bool touch = false);
    void imgui_io_mouse_wheel(float dy, bool touch = false);
    void imgui_io_key(int key, bool down);
    void imgui_io_modifiers(bool ctrl, bool shift, bool alt, bool super);
    void imgui_io_text(const char* utf8);
    void imgui_io_focus(bool focused);

} // namespace ui
