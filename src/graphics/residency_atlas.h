#pragma once

#include "core/vec2i.h"
#include "graphics/texture_handle.h"

struct sprite_src_rect;

namespace res_atlas {

    namespace detail {
        extern bool g_enabled;
        extern bool g_redirect;
    } // namespace detail

    inline bool enabled() {
        return detail::g_enabled;
    }

    inline bool render_enabled() {
        return detail::g_redirect;
    }

    bool resolve(texture_handle src, vec2i offset, vec2i size, bool grayscale, texture_handle& out_tex,
      sprite_src_rect& out_src);

    void register_source(texture_handle tex);
    void forget_source(texture_handle tex);

    void enable(int size);
    void disable();
    void reset();
    void invalidate();
    void set_preview(bool on);
    void set_render(bool on);
    void set_page_linear(bool linear);
    bool page_linear();

    void frame_pre_present();

    double fill_percent();
    double frame_time_ms();

    void log_stats();
    void dump(const char* filename);

} // namespace res_atlas
