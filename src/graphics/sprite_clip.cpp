#include "graphics/sprite_clip.h"

#include <cmath>

bool clip_sprite(sprite_src_rect& src, sprite_dst_rect& dst, const rect& clip, bool mirrored) {
    const float clip_l = (float)clip.mn.x;
    const float clip_t = (float)clip.mn.y;
    const float clip_r = (float)clip.mx.x;
    const float clip_b = (float)clip.mx.y;

    if (dst.x + dst.w <= clip_l || dst.x >= clip_r || dst.y + dst.h <= clip_t || dst.y >= clip_b || dst.w <= 0.f
        || dst.h <= 0.f) {
        return false;
    }

    const sprite_dst_rect full_dst = dst;
    const sprite_src_rect full_src = src;
    float src_x = (float)src.x;
    float src_y = (float)src.y;
    float src_w = (float)src.w;
    float src_h = (float)src.h;

    if (dst.x < clip_l) {
        const float cut = clip_l - dst.x;
        const float cut_src = cut * (src_w / dst.w);
        if (!mirrored) {
            src_x += cut_src;
        }
        src_w -= cut_src;
        dst.x = clip_l;
        dst.w -= cut;
    }
    if (dst.w > 0.f && dst.x + dst.w > clip_r) {
        const float cut = dst.x + dst.w - clip_r;
        const float cut_src = cut * (src_w / dst.w);
        if (mirrored) {
            src_x += cut_src;
        }
        src_w -= cut_src;
        dst.w -= cut;
    }
    if (dst.h > 0.f && dst.y < clip_t) {
        const float cut = clip_t - dst.y;
        const float cut_src = cut * (src_h / dst.h);
        src_y += cut_src;
        src_h -= cut_src;
        dst.y = clip_t;
        dst.h -= cut;
    }
    if (dst.h > 0.f && dst.y + dst.h > clip_b) {
        const float cut = dst.y + dst.h - clip_b;
        const float cut_src = cut * (src_h / dst.h);
        src_h -= cut_src;
        dst.h -= cut;
    }

    // Keep src/dst aspect matched: round src after float clip, then drop
    // draws that would leave a sub-pixel garbage column at the edge.
    src.x = (int)std::lround(src_x);
    src.y = (int)std::lround(src_y);
    src.w = (int)std::lround(src_w);
    src.h = (int)std::lround(src_h);
    if (src.w <= 0 || src.h <= 0 || dst.w < 0.5f || dst.h < 0.5f) {
        return false;
    }

    // Re-place dst from the rounded src: rounding shifts the src by up to half a texel, which
    // at zoom-in is several pixels and opens a gap along the row of tiles crossing the clip edge.
    // The overhang this leaves past the clip edge is cut by the renderer's clip rect.
    const float kx = full_dst.w / (float)full_src.w;
    const float ky = full_dst.h / (float)full_src.h;
    const float lead_x = (float)(src.x - full_src.x) * kx;
    dst.w = (float)src.w * kx;
    dst.h = (float)src.h * ky;
    dst.x = mirrored ? full_dst.x + full_dst.w - lead_x - dst.w : full_dst.x + lead_x;
    dst.y = full_dst.y + (float)(src.y - full_src.y) * ky;
    return true;
}
