#include "autoconfig_window.h"

#include "core/log.h"
#include "js/js_register.h"
#include "game/game_events.h"
#include "window/message_dialog.h"
#include "core/profiler.h"
#include "graphics/elements/ui_js.h"
#include "graphics/window.h"
#include "js/js_events.h"
#include "input/input.h"
#include <algorithm>
#include <unordered_map>
#include <mutex>

using autoconfig_windows = std::unordered_map<xstring, autoconfig_window *>;
autoconfig_windows* g_autoconfig_windows = nullptr;

struct event_show_window { xstring id; };
ANK_SCRIPT_EVENT(event_show_window, id)

void ANK_PERMANENT_CALLBACK(event_show_window, ev) {
    autoconfig_window::show(ev.id);
}

autoconfig_windows& autoconfig_registry() {
    if (!g_autoconfig_windows) {
        static std::mutex registry_locker;

        std::scoped_lock _(registry_locker);
        if (!g_autoconfig_windows) {
            g_autoconfig_windows = new autoconfig_windows;
        }
    }

    return *g_autoconfig_windows;
}

void ANK_REGISTER_CONFIG_ITERATOR(config_load_autoconfig_windows) {
    ui::stop_active_input();
    ui::clear_active_elements();
    for (auto& w : autoconfig_registry()) {
        w.second->load(w.second->get_section());
    }
}

void autoconfig_window::refresh_all() {
    config_load_autoconfig_windows();
}

autoconfig_window::autoconfig_window(xstring s) {
    id = s;
    assert(!strstr(s.c_str(), "::"));
    logs::info("Registered window config:%s", s.c_str());
    autoconfig_registry()[s] = this;
}

void autoconfig_window::enqueue_event(xstring sub_event, bvariant_map payload) {
    pending_events_.push_back({ sub_event, std::move(payload) });
}

void autoconfig_window::fire_pending_events() {
    constexpr int k_max_passes = 32;
    int pass = 0;

    while (!pending_events_.empty() && pass < k_max_passes) {
        auto batch = std::move(pending_events_);
        pending_events_.clear();

        for (auto &e : batch) {
            ui::dispatch_autoconfig_es_event(this, e.sub_event, e.payload);
        }

        ++pass;
    }

    if (!pending_events_.empty()) {
        logs::error("flush_pending_es_events: too many deferred passes for '%s'", get_section().c_str());
        pending_events_.clear();
    }
}

void autoconfig_window::on_restore() {
    ui.begin_widget(pos);
    ui.event(window_info{ pos }, get_section(), __func__);
    ui.end_widget();
}

void autoconfig_window::archive_load(archive arch) {
    ui::widget::archive_load(arch);

    assert(elements.size() > 0);
    _is_inited = false;
    help_id = arch.r_string("help_id");
    allow_rmb_goback = arch.r_bool("allow_rmb_goback");
    draw_underlying = arch.r_bool("draw_underlying", false);
    defer_relayout = arch.r_bool("defer_relayout", false);
    sim_time_runs = arch.r_bool("sim_time_runs");
    stack_root = arch.r_bool("stack_root", false);
    stack_group = arch.r_string("stack_group");
}

void autoconfig_window::go_back() {
    ui.event(window_info{pos}, get_section(), __func__);
}

int autoconfig_window::ui_handle_mouse() {
    ui.begin_widget(pos);

    ui.event(window_info{pos}, get_section(), __func__);
    if (g_window_manager.switch_pending) {
        ui.end_widget();
        return 0;
    }

    bool handled = ui::handle_input();

    if (allow_rmb_goback && (is_modal() || !handled)) {
        if (input_go_back_requested()) {
            window_go_back();
            ui.end_widget();
            return 1;
        }
    }

    if (input_go_back_requested()) {
        go_back();
    }

    ui.end_widget();

    if (is_modal()) {
        return 1;
    }

    return handled ? 1 : 0;
}

void autoconfig_window::before_mission_start() {
    for (auto& w : autoconfig_registry()) {
        w.second->on_mission_start();
    }
}

void autoconfig_window::draw_background(int flags) {
    if (!_is_inited) {
        init();
        _is_inited = true;
    }

    if (draw_underlying) {
        window_draw_underlying_window(UiFlags_Readonly);
    }

    ui.begin_widget(pos);
    ui.event(window_info{pos}, get_section(), __func__);
    fire_pending_events();
    ui.end_widget();
}

void autoconfig_window::draw_foreground(int flags) {
    ui_draw_foreground(flags);
}

void autoconfig_window::handle_input() {
    ui_handle_mouse();
}

window_ref autoconfig_window::stack_ref() {
    return window_ref(window_ref{}, this);
}

void autoconfig_window::ui_draw_foreground(UiFlags flags) {
    OZZY_PROFILER_FUNCTION();

    ui.begin_widget(pos);
    ui.draw(flags);
    ui.event(window_info{ pos }, get_section(), __func__);
    ui.end_widget();
}

void autoconfig_window::init() {
    ui.begin_widget(pos);
    ui.event(window_info{ pos }, get_section(), __func__);

    window_message_setup_help_id(help_id);
    _is_inited = true;
    ui.end_widget();
}

static autoconfig_window* get_window_current(xstring name) {
    auto it = autoconfig_registry().find(name);
    return (it != autoconfig_registry().end()) ? it->second : nullptr;
}

bool autoconfig_window::defers_relayout(xstring section) {
    const autoconfig_window *w = get_window_current(section);
    return w && w->defer_relayout;
}

bool autoconfig_window::draws_underlying(xstring section) {
    const autoconfig_window *w = get_window_current(section);
    return w && w->draw_underlying;
}

// A script window's pos is computed once from the screen size; this lets an open window follow a resize.
static void __window_set_pos(xstring section, int x, int y) {
    if (autoconfig_window *w = get_window_current(section)) {
        w->pos = {x, y};
    }
}
ANK_FUNCTION_3(__window_set_pos)

void autoconfig_window::show(xstring section) {
    auto it = autoconfig_registry().find(section);
    if (it == autoconfig_registry().end()) {
        logs::error("autoconfig_window_show: unknown section '%s'", section.c_str());
        return;
    }
    autoconfig_window* w = it->second;
    w->init();
    g_window_manager.show(w->stack_ref());
}

autoconfig_window* autoconfig_window::find(xstring section) {
    auto it = autoconfig_registry().find(section);
    if (it == autoconfig_registry().end()) {
        return nullptr;
    }
    return it->second;
}

struct autoconfig_section_window : window_base {
    explicit autoconfig_section_window(const window_base& window) : window_base(window) {}

    void draw_background(int flags) override {
        if (window_base* w = autoconfig_window::find(id)) {
            w->draw_background(flags);
        }
    }

    void draw_foreground(int flags) override {
        if (window_base* w = autoconfig_window::find(id)) {
            w->draw_foreground(flags);
        }
    }

    void handle_input() override {
        if (window_base* w = autoconfig_window::find(id)) {
            w->handle_input();
        }
    }

    void on_restore() override {
        if (window_base* w = autoconfig_window::find(id)) {
            w->on_restore();
        }
    }
};

void autoconfig_window::unregister_section(xstring section) {
    auto it = autoconfig_registry().find(section);
    if (it != autoconfig_registry().end()) {
        window_base* window = it->second;
        g_window_manager.replace(window, std::make_shared<autoconfig_section_window>(*window));
    }
    autoconfig_registry().erase(section);
}