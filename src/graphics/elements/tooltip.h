#pragma once

#include "core/vec2i.h"
#include "core/string.h"
#include "core/xstring.h"
#include "core/xfunction.h"

struct tooltip_context {
    vec2i mpos;
    int high_priority = 0;
    xstring text;

    void set(int t, textid tx);
    void set(int t, pcstr tx);
    void set(int t, const xstring &tx);

    void draw_box(int x, int y, int width, int height);
    void draw_tooltip();
    bool should_draw_tooltip();
    void reset();
    void reset_timer();
};

void tooltip_handle(xfunction<void(tooltip_context*)> func);
