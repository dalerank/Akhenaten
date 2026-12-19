#pragma once

#include <cstdint>

#include "graphics/texture_handle.h"

namespace render_stats {

    enum e_phase {
        phase_update,
        phase_assets,
        phase_sound,
        phase_window,
        phase_ui_frame,
        phase_win_background,
        phase_sidebar,
        phase_top_menu,
        phase_tooltip,
        phase_record,
        phase_merge,
        phase_sort,
        phase_execute,
        phase_ui_record,
        phase_ui_render,
        phase_input,
        phase_device,
        phase_hud,
        phase_debug,
        phase_imgui,
        phase_atlas,
        phase_present,
        phase_count
    };

    const char* phase_name(e_phase phase);

    struct frame_t {
        uint32_t draws = 0;
        uint32_t resident = 0;
        uint32_t texture_switches = 0;
        uint32_t blend_switches = 0;
        uint32_t batches = 0;
        uint32_t flushes = 0;
        uint32_t window_immediate = 0;
        double frame_ms = 0.0;
        double draw_ms = 0.0;
        double present_ms = 0.0;
        double phase_ms[phase_count] = {};
    };

    struct phase_scope {
        explicit phase_scope(e_phase phase);
        ~phase_scope();

        int prev;
        bool active;
    };

    void note_draw(texture_handle texture, int blend, bool linear, bool resident);
    void note_break();
    void note_flush();
    void note_primitive();

    void window_draw_begin();
    void window_draw_end();

    struct recorded_scope {
        recorded_scope();
        ~recorded_scope();
    };

    void frame_begin();
    void frame_draw_done();
    void frame_end();

    const frame_t& last_frame();
    uint32_t take_average(frame_t& out);

} // namespace render_stats
