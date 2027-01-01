#include "graphics/painter.h"
#include "core/main_thread.h"

#include "core/profiler.h"
#include "graphics/image.h"
#include "graphics/render_stats.h"
#include "graphics/residency_atlas.h"
#include "graphics/render_device.h"
#include "graphics/sprite_clip.h"
#include "graphics/view/view.h"

#include <algorithm>

struct painter::sprite_source {
    texture_handle texture = nullptr;
    sprite_src_rect src;
    bool resident = false;
};

bool painter::choose_source(const sprite_request& req, bool grayscale, sprite_source& out) {
    const bool found
      = res_atlas::enabled() && res_atlas::resolve(req.texture, req.offset, req.size, grayscale, out.texture, out.src);
    out.resident = found && res_atlas::render_enabled();
    if (out.resident) {
        return true;
    }

    out.texture = grayscale ? g_render.grayscale_texture(req.texture, req.offset, req.size) : req.texture;
    if (out.texture == nullptr) {
        return false;
    }
    out.src = grayscale ? sprite_src_rect{0, 0, req.size.x, req.size.y}
                        : sprite_src_rect{req.offset.x, req.offset.y, req.size.x, req.size.y};
    return true;
}

struct painter::sprite_tint {
    uint8_t r, g, b, a;
    int blend;
};

painter::sprite_tint painter::tint_and_blend(color tint, ImgFlags flags, texture_handle texture) {
    int mod_r = (tint & COLOR_CHANNEL_RED) >> COLOR_BITSHIFT_RED;
    int mod_g = (tint & COLOR_CHANNEL_GREEN) >> COLOR_BITSHIFT_GREEN;
    int mod_b = (tint & COLOR_CHANNEL_BLUE) >> COLOR_BITSHIFT_BLUE;
    const int mod_a = (tint & COLOR_CHANNEL_ALPHA) >> COLOR_BITSHIFT_ALPHA;

    // Faded draws stay in the premultiplied blend mode by scaling the tint with the alpha, so a
    // run of sprites never switches blend mode (which ends an SDL batch). Only PNG textures with
    // straight alpha keep the plain blend.
    const bool alpha = !!(flags & ImgFlag_Alpha);
    const bool straight = alpha && g_render.is_straight_alpha(texture);
    if (alpha && !straight) {
        mod_r = (mod_r * mod_a + 127) / 255;
        mod_g = (mod_g * mod_a + 127) / 255;
        mod_b = (mod_b * mod_a + 127) / 255;
    }
    const int blend = straight ? (int)g_render.straight_alpha() : (int)g_render.premult_alpha();
    return {(uint8_t)mod_r, (uint8_t)mod_g, (uint8_t)mod_b, (uint8_t)mod_a, blend};
}

sprite_dst_rect painter::place_sprite(vec2i pos, vec2i size, float render_scale, float x_scale_factor,
  float y_scale_factor) {
    if (render_scale < 1.0f) {
        // hack to prevent ugly dark borders around sprites -- yes, there's DEFINITELY a better way to do this,
        // but I can't be arsed to find it. I tried, I gave up.
        return {static_cast<float>(pos.x * render_scale - 0.25), static_cast<float>(pos.y * render_scale - 0.25),
          static_cast<float>(size.x * x_scale_factor + 0.5), static_cast<float>(size.y * y_scale_factor + 0.5)};
    }
    return {pos.x * render_scale, pos.y * render_scale, size.x * x_scale_factor, size.y * y_scale_factor};
}

bool painter::submit_sprite(const sprite_request& req, float render_scale) {
    if (req.texture == nullptr) {
        return false;
    }

    const bool grayscale = !!(req.flags & ImgFlag_Grayscale);
    sprite_source source;
    if (!choose_source(req, grayscale, source)) {
        return false;
    }

    color tint = grayscale ? COLOR_WHITE : req.tint;
    if (!tint) {
        tint = COLOR_MASK_NONE;
    }
    const sprite_tint mod = tint_and_blend(tint, req.flags, req.texture);

    const float x_scale_factor = req.scale_x * render_scale;
    const float y_scale_factor = req.scale_y * render_scale;
    sprite_dst_rect dst = place_sprite(req.pos, req.size, render_scale, x_scale_factor, y_scale_factor);

    const bool mirrored = !!(req.flags & ImgFlag_Mirrored);
    const rect clip = g_render.clip_rectangle();
    if (clip.valid() && req.angle == 0.0 && !clip_sprite(source.src, dst, clip, mirrored)) {
        return false;
    }

    const bool linear = !!(req.flags & ImgFlag_Linear) || std::min(x_scale_factor, y_scale_factor) < 1.0f;
    render_stats::note_draw(source.texture, mod.blend, linear, source.resident);
    g_render.draw_sprite(sprite_draw_t{g_render.material(source.texture, mod.blend, linear), source.src.x, source.src.y,
      source.src.w, source.src.h, dst.x, dst.y, dst.w, dst.h, mod.r, mod.g, mod.b, mod.a, req.angle, mirrored});
    return true;
}

void painter::draw(const sprite_request& req) {
    main_thread::check("painter::draw");
    OZZY_PROFILER_FUNCTION();
    if (!submit_sprite(req, global_render_scale) || !(req.flags & ImgFlag_Debug)) {
        return;
    }

    const vec2i scaled_size{
      (int)(req.size.x * req.scale_x * global_render_scale), (int)(req.size.y * req.scale_y * global_render_scale)};
    render_queue().push_debug(render_command_t::ert_draw_rect, render_cmd::Pixel{req.pos * global_render_scale},
      render_cmd::Size{scaled_size}, render_cmd::Mask{COLOR_RED}, render_cmd::Location{SOURCE_LOCATION});
}

void painter::draw_image(const image_t* img, vec2i pos, color color, float scale, ImgFlags flags) {
    OZZY_PROFILER_FUNCTION();

    if (!img) {
        return;
    }

    if (!img->atlas.p_atlas) {
        return;
    }

    vec2i offset = img->atlas.offset;
    vec2i size = { img->width, img->height };
    if (offset.x >= 0 && offset.y >= 0) {
        draw(sprite_request{img->atlas.p_atlas->texture, offset, size, pos, scale, scale, color, 0, flags});
    }
}

vec2i painter::sprite_anchor(const image_t& img, vec2i p, bool mirrored) {
    const vec2i offset = img.animation.sprite_offset;
    return p - vec2i{mirrored ? img.width - offset.x : offset.x, offset.y};
}

vec2i painter::drawtile_anchor(const image_t& img, vec2i p) {
    return p + vec2i{0, HALF_TILE_HEIGHT_PIXELS * (img.isometric_size() + 1) - img.height};
}

vec2i painter::ornament_anchor(const image_t& base, vec2i p) {
    return drawtile_anchor(base, p + base.animation.sprite_offset);
}

vec2i painter::from_below_anchor(const image_t& img, vec2i p) {
    return p - vec2i{0, img.height};
}

void painter::img_generic(int image_id, vec2i p, color color_mask, float scale, ImgFlags flags) {
    OZZY_PROFILER_FUNCTION();
    img_generic(image_get(image_id), p, color_mask, scale, flags);
}

void painter::img_generic(const image_desc& imgd, vec2i p, color color_mask, float scale) {
    draw_image(image_get(imgd), p, color_mask, scale);
}

void painter::img_sprite(int image_id, vec2i p, color color_mask, float scale, ImgFlags flags) {
    OZZY_PROFILER_FUNCTION();

    const image_t *img = image_get(image_id);
    if (!img) {
        return;
    }

    const bool mirrored = (img->offset_mirror != 0);
    if (mirrored) {
        img = img->mirrored_img;
        if (!img) {
            return;
        }
        flags |= ImgFlag_Mirrored;
    }

    draw_image(img, sprite_anchor(*img, p, mirrored), color_mask, scale, flags);
}

void painter::img_ornament(int image_id, int base_id, vec2i p, color color_mask, float scale) {
    OZZY_PROFILER_FUNCTION();

    const image_t *img = image_get(image_id);
    const image_t *base = image_get(base_id);
    if (!img || !base) {
        return;
    }
    draw_image(img, ornament_anchor(*base, p), color_mask, scale);
}

void painter::img_from_below(int image_id, vec2i p, color color_mask, float scale) {
    OZZY_PROFILER_FUNCTION();

    const image_t *img = image_get(image_id);
    if (!img) {
        return;
    }
    draw_image(img, from_below_anchor(*img, p), color_mask, scale);
}

void painter::fill_rect(vec2i start, vec2i size, color color) {
    g_render.fill_rect(start, size, color);
}

void painter::draw_rect(vec2i start, vec2i size, color color) {
    OZZY_PROFILER_FUNCTION();

    g_render.draw_rect(start, size, color);
}

void painter::img_letter(const image_t* img, e_font font, int letter_id, vec2i p, color color_mask, float scale) {
    const font_definition* def = fonts().definition(font);
    if (!color_mask) {
        color_mask = def->tint;
    }

    if (def->outline > 0) {
        const color outline_color = def->outline_color ? (color)def->outline_color : (color)0xff000000;
        const int r = def->outline;
        for (int dy = -r; dy <= r; ++dy) {
            for (int dx = -r; dx <= r; ++dx) {
                if ((dx == 0 && dy == 0) || dx * dx + dy * dy > r * r + 1) {
                    continue;
                }
                draw_image(img, p + vec2i{dx, dy}, outline_color, scale);
            }
        }
    }

    for (int i = 0; i < def->shadow_passes; ++i) {
        draw_image(img, p + def->shadow_offset, def->shadow_color, scale);
    }

    draw_image(img, p, color_mask, scale);
}

void painter::img_generic(const image_t* img, vec2i p, color color_mask, float scale, ImgFlags flags) {
    if (!img) {
        return;
    }

    vec2i offset{ 0, 0 };
    if (!!(flags & ImgFlag_InternalOffset)) {
        offset = img->animation.sprite_offset;
    }
    if (img->offset_mirror != 0) {
        img = img->mirrored_img;
        if (!img) {
            return;
        }
        flags |= ImgFlag_Mirrored;
    }

    draw_image(img, p - offset, color_mask, scale, flags);
}

const image_t *painter::isometric_from_drawtile(int image_id, vec2i pos, color color_mask, ImgFlags flags) {
    OZZY_PROFILER_FUNCTION();

    const image_t *img = image_get(image_id);
    if (!img) {
        return nullptr;
    }

    draw_image(img, drawtile_anchor(*img, pos), color_mask, 1.f, flags);
    return img;
}

void painter::isometric_from_drawtile_top(int image_id, vec2i pos, color color_mask, ImgFlags flags) {
    OZZY_PROFILER_FUNCTION();

    const image_t *img = image_get(image_id);
    if (!img || !img->isometric_top) {
        return;
    }

    draw_image(img->isometric_top, drawtile_anchor(*img->isometric_top, pos), color_mask, 1.f, flags);
}

void painter::img_isometric(int image_id, vec2i p, color color_mask, float scale, ImgFlags flags) {
    const image_t* img = image_get(image_id);
    if (!img) {
        return;
    }
    const int ydiff = image_iso_top_offset_y(img);
    draw_image(img, drawtile_anchor(*img, p + vec2i{0, ydiff}), color_mask, scale, flags);
    if (img->isometric_top) {
        draw_image(img->isometric_top, drawtile_anchor(*img->isometric_top, p), color_mask, scale, flags);
    }
}

painter make_painter() {
    painter ctx;
    ctx.view = &camera();
    ctx.global_render_scale = g_render.scale();

    return ctx;
}
