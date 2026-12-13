#include "js_window_registry.h"

#include "window/window_info.h"
#include "js/js_register.h"
#include "js/js_struct.h"
#include "core/profiler.h"
#include "graphics/elements/ui_js.h"
#include "graphics/elements/ui_scope_property.h"
#include "core/log.h"
#include "city/constants.h"
#include <algorithm>
#include <cstring>
#include <vector>

std::vector<std::unique_ptr<js_building_info_window>> building_windows;
std::vector<std::unique_ptr<js_figure_info_window>> figure_windows;
std::vector<std::unique_ptr<js_terrain_info_window>> terrain_windows;
hvector<std::unique_ptr<js_advisor_window>, ADVISOR_MAX> advisor_windows;
hvector<std::unique_ptr<js_common_window>, 32> common_windows;
hvector<std::unique_ptr<js_common_modal_window>, 32> modal_windows;

void clear_es_builing_window() {
    logs::info("JS Window Registry: Clearing %d registered windows", (int)building_windows.size());
    for (auto& w : building_windows) {
        info_windows().unregister(w.get());
    }
    building_windows.clear();
}

void register_es_building_info_window(pcstr name) {
    logs::info("JS Window Registry: Registering window '%s'", name);

    auto window = std::make_unique<js_building_info_window>();
    window->window_name = name;
    info_windows().register_building(window.get());
    building_windows.push_back(std::move(window));
}
ANK_REGISTER_ES_ITERATOR(building_info_window, register_es_building_info_window, clear_es_builing_window);

void clear_es_figure_info_window() {
    logs::info("JS Window Registry: Clearing %d registered figure windows", (int)figure_windows.size());
    for (auto& w : figure_windows) {
        info_windows().unregister(w.get());
    }
    figure_windows.clear();
}

void register_es_figure_info_window(pcstr name) {
    logs::info("JS Window Registry: Registering figure window '%s'", name);

    auto window = std::make_unique<js_figure_info_window>();
    window->window_name = name;
    info_windows().register_figure(window.get());
    figure_windows.push_back(std::move(window));
}
ANK_REGISTER_ES_ITERATOR(figure_info_window, register_es_figure_info_window, clear_es_figure_info_window);

void register_es_figure_enemy_info_window(pcstr name) {
    register_es_figure_info_window(name);
}
ANK_REGISTER_ES_ITERATOR(figure_enemy_info_window, register_es_figure_enemy_info_window, clear_es_figure_info_window);

void clear_es_terrain_info_window() {
    logs::info("JS Window Registry: Clearing %d registered terrain windows", (int)terrain_windows.size());
    for (auto& w : terrain_windows) {
        info_windows().unregister(w.get());
    }
    terrain_windows.clear();
}

void register_es_terrain_info_window(pcstr name) {
    logs::info("JS Window Registry: Registering terrain window '%s'", name);

    auto window = std::make_unique<js_terrain_info_window>();
    window->window_name = name;
    info_windows().register_terrain(window.get());
    terrain_windows.push_back(std::move(window));
}
ANK_REGISTER_ES_ITERATOR(terrain_info_window, register_es_terrain_info_window, clear_es_terrain_info_window);

void register_es_advisor_window(pcstr name) {
    e_advisor adv = ADVISOR_NONE;
    g_config_arch.r_section(name, [&] (archive arch) {
        adv = arch.r_type<e_advisor>("advisor");
    });

    if (adv == ADVISOR_NONE) {
        logs::info("JS Window Registry: Unknown advisor window name '%s', skipping", name);
        return;
    }

    logs::info("JS Window Registry: Registering advisor window '%s' for advisor %d", name, (int)adv);

    if (advisor_windows.size() < ADVISOR_MAX) {
        advisor_windows.resize(ADVISOR_MAX);
    }

    auto window = std::make_unique<js_advisor_window>(name);
    advisor_windows[adv] = std::move(window);
}

void clear_es_advisor_window() {
    logs::info("JS Window Registry: Clearing %d registered advisor windows", (int)advisor_windows.size());
    for (auto &w : advisor_windows) {
        if (!w) {
            continue;
        }
        autoconfig_window::unregister_section(w->get_section());
    }
    advisor_windows.clear();
}
ANK_REGISTER_ES_ITERATOR(advisor_window, register_es_advisor_window, clear_es_advisor_window);

void register_es_common_window(pcstr name) {
    logs::info("JS Window Registry: Registering script window '%s'", name);
    auto w = std::make_unique<js_common_window>(name);
    common_windows.push_back(std::move(w));
}

void clear_es_common_window() {
    logs::info("JS Window Registry: Clearing %d registered common windows", (int)common_windows.size());
    for (auto &w : common_windows) {
        verify_no_crash(w);
        autoconfig_window::unregister_section(w->get_section());
    }
    common_windows.clear();
}
ANK_REGISTER_ES_ITERATOR(window, register_es_common_window, clear_es_common_window);

void register_es_modal_window(pcstr name) {
    logs::info("JS Window Registry: Registering modal script window '%s'", name);
    auto w = std::make_unique<js_common_modal_window>(name);
    modal_windows.push_back(std::move(w));
}

void clear_es_modal_window() {
    logs::info("JS Window Registry: Clearing %d registered modal windows", (int)modal_windows.size());
    for (auto &w : modal_windows) {
        verify_no_crash(w);
        autoconfig_window::unregister_section(w->get_section());
    }
    modal_windows.clear();
}
ANK_REGISTER_ES_ITERATOR(modal_window, register_es_modal_window, clear_es_modal_window);

void js_building_info_window::init(object_info &c) {
    verify_no_crash(!window_name.empty());
    building_info_window::init(c);
}

void js_advisor_window::ui_draw_foreground(UiFlags flags) {
    ui_scope_property holder;
    ui.format_all(&holder);
    advisor_window::ui_draw_foreground(flags);
}

js_window_registry &js_window_registry::instance() {
    static js_window_registry registry;
    return registry;
}

advisor_window *js_window_registry::get_advisor_window(e_advisor adv) const {
    if (adv >= ADVISOR_MAX) {
        return nullptr;
    }

    return advisor_windows[adv].get();
}

bool js_window_registry::is_advisor_window(xstring id) const {
    return std::any_of(advisor_windows.begin(), advisor_windows.end(),
      [&id](const std::unique_ptr<js_advisor_window>& w) { return w && w->window_name == id; });
}
