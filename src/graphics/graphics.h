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

void graphics_set_clip_rectangle(vec2i pos, vec2i size);
bool graphics_inside_clip_rectangle(vec2i pos);
rect graphics_clip_rectangle();
void graphics_reset_clip_rectangle();

void graphics_draw_line(vec2i start, vec2i end, color color);
void graphics_draw_vertical_line(vec2i start, int ny, color color);
void graphics_draw_horizontal_line(vec2i start, int nx, color color);
void graphics_draw_pixel(vec2i pixel, color color);
void graphics_draw_rect(vec2i start, vec2i size, color color);
void graphics_fill_rect(vec2i start, vec2i size, color color);

void graphics_shade_rect(vec2i start, vec2i size, int darkness);

namespace ui {
    namespace textured {
        void graphics_draw_background(painter&, int image_id, float scale, vec2i offset, bool fit);
    }
}

int graphics_save_to_texture(int image_id, vec2i pos, vec2i size);
int graphics_ensure_saved_texture(int image_id, vec2i size);
bool graphics_begin_saved_texture_target(int image_id);
void graphics_end_saved_texture_target();
void graphics_clear_saved_texture(int image_id, color clr);
void graphics_delete_saved_texture(int image_id);
void graphics_draw_from_texture(int image_id, vec2i pos, vec2i size);

enum ImgFlag_ {
    ImgFlag_None = 0,
    ImgFlag_Alpha = (1 << 1),
    ImgFlag_Grayscale = (1 << 2),
    ImgFlag_Mirrored = (1 << 3),
    ImgFlag_InternalOffset = (1 << 4),
    ImgFlag_Debug = (1 << 5),
};

using ImgFlags = uint32_t;
