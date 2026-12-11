#include "window.h"

#include "core/log.h"
#include "core/profiler.h"
#include "core/frame_hooks.h"
#include "input/cursor.h"
#include "input/hotkey.h"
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

struct function_window : window_base {
    window_type type;

    explicit function_window(const window_type& window) : type(window) {
        id = window.id;
        sim_time_runs = window.sim_time_runs;
        stack_root = window.stack_root;
        city_sounds = window.city_sounds;
        stack_group = window.stack_group;
    }

    void draw_background(int flags) override {
        if (type.draw_background) {
            type.draw_background(flags);
        }
    }

    void draw_foreground(int flags) override {
        if (type.draw_foreground) {
            type.draw_foreground(flags);
        }
    }

    void handle_input() override {
        if (type.handle_input) {
            type.handle_input();
        }
    }

    void draw_tooltip(tooltip_context* c) override {
        if (type.draw_tooltip) {
            type.draw_tooltip(c);
        }
    }
};

void window_base::on_restore() {
    ui::event(event_window_back{vec2i{0, 0}}, id.c_str(), "on_restore");
}

window_ref window_base::stack_ref() {
    return window_ref(window_ref{}, this);
}

static void reset_input() {
    touch_input().reset(true);
    scroll_state().stop();
}

static bool same_stack_group(const window_base& a, const window_base& b) {
    const xstring& group_a = a.stack_group.empty() ? a.id : a.stack_group;
    const xstring& group_b = b.stack_group.empty() ? b.id : b.stack_group;
    return !group_a.empty() && group_a == group_b;
}

windows_manager_t::busy_scope::busy_scope() {
    ++g_window_manager.busy;
}

windows_manager_t::busy_scope::~busy_scope() {
    auto& data = g_window_manager;
    if (--data.busy == 0 && data.switch_pending) {
        data.switch_shown();
    }
}

void windows_manager_t::request_switch(bool restore) {
    restore_pending = restore;
    switch_pending = true;
    if (busy == 0) {
        switch_shown();
    }
}

void windows_manager_t::switch_shown() {
    switch_pending = false;
    reset_input();
    ui::stop_active_input();
    ui::clear_active_elements();

    shown = stack;
    shown_depth = depth;
    current_window = depth > 0 ? shown[depth - 1].get() : nullptr;
    if (!current_window) {
        return;
    }

    if (restore_pending) {
        restore_pending = false;
        const window_ref restored = shown[depth - 1];
        restored->on_restore();
    }
    events::emit(event_sim_time_runs{current_window->sim_time_runs});
}

void windows_manager_t::drop_above_root() {
    const int drop = stack[0]->stack_root ? 1 : 0;
    logs::error("window_show: %d windows open, '%s' is dropped to show a new one", window_stack_capacity,
      stack[drop]->id.c_str());
    for (int i = drop; i + 1 < depth; ++i) {
        stack[i] = stack[i + 1];
    }
    --depth;
}

void windows_manager_t::show(window_ref window) {
    if (window->stack_root) {
        depth = 0;
    } else if (depth > 0 && same_stack_group(*stack[depth - 1], *window)) {
        replace_top(std::move(window));
        return;
    } else if (depth == window_stack_capacity) {
        drop_above_root();
    }

    stack[depth] = std::move(window);
    ++depth;
    request_switch(false);
}

void windows_manager_t::replace_top(window_ref window) {
    if (window->stack_root || depth == 0) {
        show(std::move(window));
        return;
    }

    stack[depth - 1] = std::move(window);
    request_switch(false);
}

void windows_manager_t::replace(const window_base* old_window, const window_ref& window) {
    for (window_stack* windows : {&stack, &shown}) {
        for (window_ref& entry : *windows) {
            if (entry.get() == old_window) {
                entry = window;
            }
        }
    }
    if (current_window == old_window) {
        current_window = window.get();
    }
}

void windows_manager_t::go_back() {
    if (depth <= 1 || stack[depth - 1]->stack_root) {
        return;
    }

    --depth;
    request_switch(true);
}

bool windows_manager_t::window_is(xstring id) {
    return depth > 0 && stack[depth - 1]->id == id;
}

xstring windows_manager_t::shown_id_at_depth(int depth_below_top) const {
    if (depth_below_top < 0 || depth_below_top >= shown_depth) {
        return {};
    }
    return shown[shown_depth - 1 - depth_below_top]->id;
}

xstring window_get_id() {
    auto& data = g_window_manager;
    return data.depth > 0 ? data.stack[data.depth - 1]->id : xstring{};
}

xstring window_get_id_at_depth(int depth) {
    auto& data = g_window_manager;
    if (depth < 0 || depth >= data.depth) {
        return {};
    }
    return data.stack[data.depth - 1 - depth]->id;
}

void window_show(const window_type* window) {
    g_window_manager.show(std::make_shared<function_window>(*window));
}

void window_replace_top(const window_type* window) {
    g_window_manager.replace_top(std::make_shared<function_window>(*window));
}

void window_go_back() {
    g_window_manager.go_back();
}

void windows_manager_t::update_input_after() {
    if (current_window) {
        input_cursor_update(current_window->id);
    }
    hotkey_state().reset();
}

void windows_manager_t::handle_input() {
    busy_scope busy_input;
    if (current_window) {
        current_window->handle_input();
    }
}

void windows_manager_t::handle_tooltip() {
    if (current_window) {
        window_base* window = current_window;
        tooltip_handle([window](tooltip_context* c) { window->draw_tooltip(c); });
    }
}

void window_draw() {
    auto& data = g_window_manager;
    windows_manager_t::busy_scope busy_draw;
    ui::imgui_frame_begin();
    frame_events().on_ui_frame_begin.run();
    ui::begin_frame();

    window_base* w = data.current_window;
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
    if (behind_depth >= data.shown_depth) {
        return;
    }

    ++data.underlying_windows_redrawing;
    window_base* window_behind = data.shown[data.shown_depth - 1 - behind_depth].get();
    ui::stack_window_scope scope(behind_depth);
    window_behind->draw_background(flags);
    window_behind->draw_foreground(flags);
    --data.underlying_windows_redrawing;
}
