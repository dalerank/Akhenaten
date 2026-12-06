#pragma once

#include "core/vec2i.h"

struct painter;

namespace ui {
    namespace textured {
        void graphics_draw_background(painter& ctx, int image_id, float scale, vec2i offset, bool fit);
    }
} // namespace ui
