#pragma once

#include "core/vec2i.h"
#include "graphics/font.h"
#include "color.h"
#include "graphics/image_desc.h"
#include "graphics/render_queue.h"
#include "graphics/img_flags.h"

struct viewport_t;
struct SDL_Texture;
struct image_t;

struct sprite_request {
    SDL_Texture* texture = nullptr;
    vec2i offset;
    vec2i size;
    vec2i pos;
    float scale_x = 1.f;
    float scale_y = 1.f;
    color tint = COLOR_MASK_NONE;
    double angle = 0;
    ImgFlags flags = ImgFlag_None;
};

struct painter {
    viewport_t* view;
    float global_render_scale;

    struct recording_t {
        /// When non-null, render_queue_t::push/push_sub push here instead of globals (for parallel tile rendering).
        render_command_vec* commands = nullptr;
        render_command_vec* subcommands = nullptr;
        uint32_t tile_tint = COLOR_MASK_NONE;
    };
    recording_t recording;

    void draw(const sprite_request& req);

    void draw_image(const image_t* img, vec2i pos, color color = COLOR_WHITE, float scale = 1.f,
      ImgFlags flags = ImgFlag_None);

    const image_t* img_generic(int image_id, vec2i p, color color_mask = COLOR_MASK_NONE, float scale = 1.0f,
      ImgFlags flags = ImgFlag_None);
    const image_t* img_generic(const image_desc& img, vec2i p, color color_mask = COLOR_MASK_NONE, float scale = 1.0f);
    const image_t *img_generic(const image_t *img, vec2i p, color color_mask = COLOR_MASK_NONE, float scale = 1.0f, ImgFlags flags = ImgFlag_None);
    const image_t *img_isometric(int image_id, vec2i pixell, color color_mask, float scale, ImgFlags flags);

    const image_t *isometric_from_drawtile(int image_id, vec2i pos, color color_mask, ImgFlags flags = 0);
    const image_t *isometric_from_drawtile_top(int image_id, vec2i pos, color color_mask, ImgFlags flags = 0);
    const image_t *img_sprite(int image_id, vec2i p, color color_mask = COLOR_MASK_NONE, float scale = 1.0f, ImgFlags flags = ImgFlag_None);
    const image_t* img_ornament(int image_id, int base_id, vec2i p, color color_mask, float scale);

    const image_t* img_from_below(int image_id, vec2i p, color color_mask = COLOR_MASK_NONE, float scale = 1.0f);
    const image_t* img_letter(const image_t* img, e_font font, int letter_id, vec2i p,
      color color_mask = COLOR_MASK_NONE, float scale = 1.0f);

    void fill_rect(vec2i p, vec2i size, color color);
    void draw_rect(vec2i p, vec2i size, color color);

protected:
    void draw_drawtile(const image_t* img, vec2i pos, color color_mask, float scale, ImgFlags flags);
};

painter make_painter();

