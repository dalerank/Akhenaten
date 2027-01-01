#include "window/script_windows.h"

#include "core/log.h"
#include "core/xvalue.h"
#include "das/das_windows.h"
#include "graphics/elements/ui_event.h"
#include "graphics/elements/ui_params.h"
#include "graphics/elements/ui_scope_property.h"
#include "core/script_native.h"
#include "core/script_struct.h"
#include "window/autoconfig_window.h"
#include "window/window_advisors.h"
#include "window/window_building_info.h"
#include "window/window_figure_info.h"
#include "window/window_info.h"

#include <algorithm>

struct terrain_info_window_init {
    vec2i pos;
    int grid_offset;
    int terrain_type;
    xstring help_id;
};
ANK_REGISTER_STRUCT_WRITER(terrain_info_window_init, pos, grid_offset, terrain_type, help_id);

namespace {

    template <typename Base>
    struct script_info_window : Base {
        xstring name;

        explicit script_info_window(const xstring& window_name) : name(window_name) {}
        xstring section() const override { return name; }
    };

    struct terrain_info_window : common_info_window {
        svector<terrain_info_type, 8> related_terrain;
        xstring help_id;

        void setup(const ui::window_params& p) override {
            common_info_window::setup(p);
            related_terrain = p.related_terrain;
            help_id = p.help_id;
        }
        bool check(object_info& c) override {
            return std::find(related_terrain.begin(), related_terrain.end(), c.terrain_type) != related_terrain.end();
        }
        void init(object_info& c) override {
            const terrain_info_window_init opened{pos, c.grid_offset, c.terrain_type, help_id};
            ui.begin_widget(pos);
            ui.event(opened, "open");
            ui.event(opened, __func__);
            ui.end_widget();
        }
        void window_info_background(object_info&) override {
            ui_scope_property holder;
            ui.format_all(&holder);
        }
    };

    struct script_advisor_window : advisor_window {
        xstring name;

        explicit script_advisor_window(const xstring& window_name) : advisor_window(window_name), name(window_name) {}
        xstring section() const override { return name; }
        void ui_draw_foreground(UiFlags flags) override {
            ui_scope_property holder;
            ui.format_all(&holder);
            advisor_window::ui_draw_foreground(flags);
        }
    };

    template <bool Modal>
    struct script_window : autoconfig_window {
        xstring name;

        explicit script_window(const xstring& window_name) : autoconfig_window(window_name), name(window_name) {}
        xstring section() const override { return name; }
        bool is_modal() const override { return Modal; }
    };

} // namespace

script_windows_t::script_windows_t() = default;
script_windows_t::~script_windows_t() = default;

script_windows_t& script_windows() {
    static script_windows_t instance;
    return instance;
}

void script_windows_t::clear() {
    for (const auto& window : infos) {
        info_windows().unregister(window.get());
    }
    for (const auto& window : windows) {
        autoconfig_window::unregister_section(window->get_section());
    }
    infos.clear();
    windows.clear();
    advisors.clear();
}

void script_windows_t::reload() {
    clear();
    das_windows().reset();

    const auto add_windows = [this](pcstr kind, auto make) {
        for (const xstring& section : das_windows().sections_of(kind)) {
            windows.push_back(make(section));
        }
    };
    const auto add_infos = [this](pcstr kind, auto window, void (info_windows_t::*add)(common_info_window*)) {
        using window_t = typename decltype(window)::element_type;
        for (const xstring& section : das_windows().sections_of(kind)) {
            infos.push_back(std::make_unique<window_t>(section));
            (info_windows().*add)(infos.back().get());
        }
    };

    add_windows("modal_window", [](const xstring& name) { return std::make_unique<script_window<true>>(name); });
    add_windows("window", [](const xstring& name) { return std::make_unique<script_window<false>>(name); });
    advisors = das_windows().sections_of("advisor_window");
    add_windows("advisor_window", [](const xstring& name) { return std::make_unique<script_advisor_window>(name); });
    using figure_window = std::unique_ptr<script_info_window<figure_info_window>>;
    add_infos("terrain_info_window", std::unique_ptr<script_info_window<terrain_info_window>>(),
      &info_windows_t::register_terrain);
    add_infos("figure_enemy_info_window", figure_window(), &info_windows_t::register_figure);
    add_infos("figure_info_window", figure_window(), &info_windows_t::register_figure);
    add_infos("building_info_window", std::unique_ptr<script_info_window<building_info_window>>(),
      &info_windows_t::register_building);

    logs::info("Registered %d script windows", int(windows.size() + infos.size()));
}

bool script_windows_t::is_advisor_window(const xstring& id) const {
    return std::find(advisors.begin(), advisors.end(), id) != advisors.end();
}

advisors_state& advisors() {
    return xvalue<advisors_state>::ref();
}

e_advisor __game_last_advisor() {
    return advisors().last_shown;
}
ANK_FUNCTION(__game_last_advisor)

void __game_set_last_advisor(e_advisor advisor) {
    advisors().last_shown = advisor;
}
ANK_FUNCTION(__game_set_last_advisor)
