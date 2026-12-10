#include "window.h"

#include "core/log.h"
#include "core/profiler.h"
#include "core/frame_hooks.h"
#include "input/cursor.h"
#include "input/scroll.h"
#include "graphics/elements/ui.h"
#include "graphics/render_device.h"
#include "graphics/render_stats.h"
#include "core/tokenum.h"
#include "graphics/elements/ui_js.h"
#include "graphics/elements/ui_imgui.h"
#include "game/game_events.h"

windows_manager_t g_window_manager;

struct event_window_back { vec2i pos; };
ANK_REGISTER_STRUCT_WRITER(event_window_back, pos)

static void noop(int) {
}

static void noop_input(const mouse* m, const hotkeys* h) {
}

static void reset_input() {
    mouse::ref().reset_button_state();
    touch_input().reset(true);
    scroll_state().stop();
}

static void set_current_window(window_type* window) {
    g_window_manager.current_window = window;
    events::emit(event_sim_time_runs{window->sim_time_runs});
}

int windows_manager_t::index_at_depth(int depth_below_top) const {
    return ((queue_index - depth_below_top) % window_stack_capacity + window_stack_capacity) % window_stack_capacity;
}

bool windows_manager_t::window_is(xstring id) {
    return current_window && current_window->id == id;
}

xstring window_get_id() {
    auto& data = g_window_manager;
    return data.current_window ? data.current_window->id : xstring{};
}

xstring window_get_id_at_depth(int depth) {
    auto& data = g_window_manager;
    if (depth < 0 || depth >= data.depth) {
        return {};
    }
    return data.window_queue[data.index_at_depth(depth)].id;
}

static void install_top_window(const window_type* window) {
    auto& data = g_window_manager;
    data.window_queue[data.queue_index] = *window;
    window_type& shown = data.window_queue[data.queue_index];
    if (!shown.draw_background) {
        shown.draw_background = noop;
    }
    if (!shown.draw_foreground) {
        shown.draw_foreground = noop;
    }
    if (!shown.handle_input) {
        shown.handle_input = noop_input;
    }
    set_current_window(&shown);
}

static void begin_window_change() {
    reset_input();
    ui::stop_active_input();
    ui::clear_active_elements();
}

void window_show(const window_type* window) {
    auto& data = g_window_manager;
    begin_window_change();

    if (window->stack_root) {
        data.depth = 0;
    } else if (data.depth == window_stack_capacity) {
        logs::error("window_show: %d windows open, '%s' is dropped from the bottom to show '%s'", window_stack_capacity,
          data.window_queue[data.index_at_depth(data.depth - 1)].id.c_str(), window->id.c_str());
        --data.depth;
    }
    data.queue_index = data.index_at_depth(-1);
    ++data.depth;

    install_top_window(window);
}

void window_replace_top(const window_type* window) {
    auto& data = g_window_manager;
    if (window->stack_root || data.depth == 0) {
        window_show(window);
        return;
    }

    begin_window_change();
    install_top_window(window);
}

void window_go_back() {
    auto& data = g_window_manager;
    if (!data.current_window || data.current_window->stack_root || data.depth <= 1) {
        return;
    }

    reset_input();
    ui::stop_active_input();
    data.queue_index = data.index_at_depth(1);
    --data.depth;

    window_type& restored = data.window_queue[data.queue_index];
    ui::event(event_window_back{vec2i{0, 0}}, restored.id.c_str(), "on_restore");
    set_current_window(&restored);
}

void windows_manager_t::update_input_after() {
    if (current_window) {
        input_cursor_update(current_window->id);
    }
    hotkey_state().reset();
}

void windows_manager_t::handle_input(const mouse *m, const hotkeys *h) {
    if (current_window) {
        current_window->handle_input(m, h);
    }
}

void windows_manager_t::handle_tooltip() {
    if (current_window) {
        tooltip_handle(current_window->draw_tooltip);
    }
}

void window_draw() {
    auto& data = g_window_manager;
    ui::imgui_frame_begin();
    frame_events().on_ui_frame_begin.run();
    ui::begin_frame();

    window_type* w = data.current_window;
    if (!w) {
        return;
    }

    {
        OZZY_PROFILER_SECTION(_, "Render/Frame/Refresh");
        g_render.clear_screen();
    }

    render_stats::window_draw_begin();
    {
        ui::stack_window_scope top(0);
        {
            OZZY_PROFILER_SECTION(_, "Render/Frame/Window/Background");
            w->draw_background(UiFlags_None);
        }

        {
            OZZY_PROFILER_SECTION(_, "Render/Frame/Foreground");
            w->draw_foreground(UiFlags_None);
        }
    }

    {
        OZZY_PROFILER_SECTION(_, "Render/Frame/Tooltip");
        data.handle_tooltip();
    }

    render_stats::window_draw_end();
    ui::imgui_end_pass();
}

void window_draw_underlying_window(int flags) {
    auto& data = g_window_manager;
    const int behind_depth = data.underlying_windows_redrawing + 1;
    if (behind_depth >= data.depth) {
        return;
    }

    ++data.underlying_windows_redrawing;
    window_type* window_behind = &data.window_queue[data.index_at_depth(behind_depth)];
    ui::stack_window_scope scope(behind_depth);
    if (window_behind->draw_background) {
        window_behind->draw_background(flags);
    }
    if (window_behind->draw_foreground) {
        window_behind->draw_foreground(flags);
    }
    --data.underlying_windows_redrawing;
}
