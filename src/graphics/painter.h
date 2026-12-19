#pragma once

#include "core/vec2i.h"
#include "graphics/font.h"
#include "core/color.h"
#include "core/image_desc.h"
#include "graphics/render_queue.h"
#include "graphics/img_flags.h"

struct viewport_t;
#include "graphics/texture_handle.h"
struct image_t;
struct sprite_dst_rect;

struct sprite_request {
    texture_handle texture = nullptr;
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

    void img_generic(int image_id, vec2i p, color color_mask = COLOR_MASK_NONE, float scale = 1.0f,
      ImgFlags flags = ImgFlag_None);
    void img_generic(const image_desc& img, vec2i p, color color_mask = COLOR_MASK_NONE, float scale = 1.0f);
    void img_generic(const image_t* img, vec2i p, color color_mask = COLOR_MASK_NONE, float scale = 1.0f,
      ImgFlags flags = ImgFlag_None);
    void img_isometric(int image_id, vec2i pixell, color color_mask, float scale, ImgFlags flags);

    const image_t *isometric_from_drawtile(int image_id, vec2i pos, color color_mask, ImgFlags flags = 0);
    void isometric_from_drawtile_top(int image_id, vec2i pos, color color_mask, ImgFlags flags = 0);
    void img_sprite(int image_id, vec2i p, color color_mask = COLOR_MASK_NONE, float scale = 1.0f,
      ImgFlags flags = ImgFlag_None);
    void img_ornament(int image_id, int base_id, vec2i p, color color_mask, float scale);

    void img_from_below(int image_id, vec2i p, color color_mask = COLOR_MASK_NONE, float scale = 1.0f);
    void img_letter(const image_t* img, e_font font, int letter_id, vec2i p, color color_mask = COLOR_MASK_NONE,
      float scale = 1.0f);

    void fill_rect(vec2i p, vec2i size, color color);
    void draw_rect(vec2i p, vec2i size, color color);

private:
    struct sprite_source;
    struct sprite_tint;

    static bool choose_source(const sprite_request& req, bool grayscale, sprite_source& out);
    static sprite_tint tint_and_blend(color tint, ImgFlags flags, texture_handle texture);
    static sprite_dst_rect place_sprite(vec2i pos, vec2i size, float render_scale, float x_scale_factor,
      float y_scale_factor);
    static bool submit_sprite(const sprite_request& req, float render_scale);
    static vec2i sprite_anchor(const image_t& img, vec2i p, bool mirrored);
    static vec2i drawtile_anchor(const image_t& img, vec2i p);
    static vec2i ornament_anchor(const image_t& base, vec2i p);
    static vec2i from_below_anchor(const image_t& img, vec2i p);
};

painter make_painter();

