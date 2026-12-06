#pragma once

#include "core/vec2i.h"
#include "graphics/color.h"
#include <type_traits>
#include <vector>
#include "core/hvector.h"
#include "graphics/font.h"
#include "graphics/animkeys.h"
#include "graphics/render_queue.h"

struct painter;
struct image_t;
struct image_desc;

namespace ui {
    namespace textured {
        void graphics_draw_background(painter&, int image_id, float scale, vec2i offset, bool fit);
    }
}

enum ImgFlag_ {
    ImgFlag_None = 0,
    ImgFlag_Alpha = (1 << 1),
    ImgFlag_Grayscale = (1 << 2),
    ImgFlag_Mirrored = (1 << 3),
    ImgFlag_InternalOffset = (1 << 4),
    ImgFlag_Debug = (1 << 5),
};

using ImgFlags = uint32_t;
