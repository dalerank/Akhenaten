#pragma once

#include "core/vec2i.h"

struct screen_t {
    int width;
    int height;
    vec2i dialog_offset;
    bool cli_fullscreen = false;

    vec2i size() const { return {width, height}; }
    void set_resolution(int width, int height);
    bool is_fullscreen(bool check_cli = true) const;
    void set_fullscreen(bool v);
};

screen_t& screen_state();

inline int screen_width() {
    return screen_state().width;
}
inline int screen_height() {
    return screen_state().height;
}

inline int screen_dialog_offset_x() {
    return screen_state().dialog_offset.x;
}
inline int screen_dialog_offset_y() {
    return screen_state().dialog_offset.y;
}
