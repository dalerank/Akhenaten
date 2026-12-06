#pragma once

#include "core/vec2i.h"

struct sprite_src_rect {
    int x, y, w, h;
};

struct sprite_dst_rect {
    float x, y, w, h;
};

bool clip_sprite(sprite_src_rect& src, sprite_dst_rect& dst, const rect& clip, bool mirrored);
