#pragma once

#include "core/variant.h"
#include "core/xstring.h"

#include <string>
#include <vector>

struct das_window;
struct das_windows_program;

namespace das {
    class Context;
} // namespace das

namespace ui {
    struct widget;
    struct window_params;
} // namespace ui

struct das_windows_t {
    bool load(pcstr scripts_folder);
    const std::string& load_error() const { return error; }
    void shutdown();
    bool is_running() const;
    void reset();

    das_window* find(const xstring& section) const;
    void set_argument(const xstring& section, int value);
    int argument(const das_window& window) const;
    std::vector<xstring> sections() const;
    std::vector<xstring> sections_of(const xstring& kind) const;

    bool config(das_window& window, ui::window_params& params);
    void event(das_window& window, ui::widget& w, const xstring& name, const bvariant_map& payload);
    bvariant call(das_window& window, ui::widget& w, const xstring& method, const bvariant_map& payload);
    void game_event(const xstring& name, const bvariant_map& payload);
    void send(const xstring& section, const xstring& name, const bvariant_map& payload = {});
    void send_after_frame(const xstring& section, const xstring& name);
    void* object(const xstring& section, pcstr type, const das::Context& caller);

private:
    das_windows_program* program = nullptr;
    std::string error;
};

das_windows_t& das_windows();
