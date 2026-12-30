#include "das/script_refresh.h"

#include "core/animation.h"
#include "core/config_registry.h"
#include "core/frame_hooks.h"
#include "core/log.h"
#include "das/das_vm.h"
#include "game/session.h"
#include "graphics/window.h"
#include "input/input.h"
#include "widget/debug_console.h"
#include "window/autoconfig_window.h"
#include "window/script_windows.h"
#include "window/window_info.h"

declare_console_command_p(reload_scripts) {
    out.println("Reloading the scripts...");
    das_vm().request_reload();
    das_vm().request_refresh();
}

script_refresh_t& script_refresh() {
    static script_refresh_t instance;
    return instance;
}

void script_refresh_t::request_relayout() {
    _relayout_pending = true;
    _relayout_requested_at = time_get_millis();
}

// Laying out re-creates every script window, including the one on screen. Wait until the size has
// settled and no button is held: the interface-scale arrows repeat while pressed and resize on each
// step, and a window rebuilt mid-press loses its state. Windows that hold unsaved edits while the size
// changes (display options, game options) set defer_relayout and keep themselves centred meanwhile.
bool script_refresh_t::relayout_ready() const {
    constexpr time_millis settle_ms = 300;
    if (!_relayout_pending || time_get_millis() - _relayout_requested_at < settle_ms) {
        return false;
    }
    using input::mouse_button;
    if (input::down(mouse_button::left) || input::down(mouse_button::right) || input::down(mouse_button::middle)) {
        return false;
    }
    // A popup over a deferring window draws it underneath, so the reload would rebuild that one too.
    for (int depth = 0; depth < window_stack_capacity; ++depth) {
        const xstring id = window_get_id_at_depth(depth);
        if (autoconfig_window::defers_relayout(id)) {
            return false;
        }
        if (!autoconfig_window::draws_underlying(id)) {
            break;
        }
    }
    return true;
}

void script_refresh_t::load_configs() {
    animation_t::global_hashtime = frame_events().frame;
    das_vm().load_tables();
    for (config::ArchiveIterator* s = config::ArchiveIterator::tail; s; s = s->next) {
        s->func();
    }
}

bool script_refresh_t::sync() {
    const bool reloaded = das_vm().reload();
    const bool full = das_vm().take_refresh_request() || reloaded;
    const bool relayout = relayout_ready();
    if (!full && !relayout) {
        return false;
    }
    _relayout_pending = false;

    const time_millis started = time_get_millis();
    script_windows().reload();
    if (full) {
        load_configs();
    } else {
        autoconfig_window::refresh_all();
        info_windows().load_configs();
    }
    logs::info("[scripts] refresh=%s elapsed_ms=%u", full ? "full" : "windows",
      (unsigned)(time_get_millis() - started));
    return full;
}

void script_refresh_t::frame_end() {
    if (sync()) {
        game_session().reload_objects();
    }
}
