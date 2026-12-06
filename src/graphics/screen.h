#pragma once

#include "core/vec2i.h"

constexpr int dialog_base_width = 640;
constexpr int dialog_base_height = 480;

struct screen_t {
    int width = 0;
    int height = 0;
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
