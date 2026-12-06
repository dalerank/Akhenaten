#pragma once

#include "core/xvalue.h"
#include "input/cursor.h"

struct platform_cursor_t {
    int current_id = CURSOR_ARROW;
    int scale_percentage = 100;
    int built_generation = 0;

    void init(int scale_percentage);
    void set(int cursor_id);
    cursor_shape current() const { return static_cast<cursor_shape>(current_id); }

    static cursor_scale scale_for(int scale_percentage);

private:
    void* cursors[CURSOR_MAX] = {};
    void* surfaces[CURSOR_MAX] = {};

    void build();
    void* generate_cursor_surface(const char* data, int width, int height);
};
