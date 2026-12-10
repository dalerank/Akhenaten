#pragma once

#include "input/mouse.h"
#include "core/string.h"
#include "core/vec2i.h"

namespace ui {
    namespace textured {
        void button_border_draw(vec2i pos, vec2i size, bool has_focus);
    }
}

extern void (*button_border_draw)(vec2i, vec2i, bool);

