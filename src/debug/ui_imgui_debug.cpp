#include "dev/debug.h"
#include "widget/debug_console.h"
#include "graphics/elements/ui_imgui.h"
#include "graphics/render_stats.h"
#include "core/console_command.h"
#include "imgui.h"

ANK_REGISTER_PROPS_ITERATOR(config_show_ui_imgui_properties);
void config_show_ui_imgui_properties(bool header) {
    if (header) {
        return;
    }

    if (!ImGui::TreeNodeEx("Game UI", ImGuiTreeNodeFlags_None, "Game UI")) {
        return;
    }

    ui::imgui_debug_windows_t& windows = ui::imgui_debug_windows();
    ImGui::Checkbox("Metrics/Debugger", &windows.metrics);
    ImGui::Checkbox("ID stack tool", &windows.id_stack);
    ImGui::Checkbox("Debug log", &windows.debug_log);

    const render_stats::frame_t& frame = render_stats::last_frame();
    ImGui::BeginTable("Game UI", 2, ImGuiTableFlags_BordersOuter | ImGuiTableFlags_Resizable);
    game_debug_show_property("frame ms", frame.frame_ms, true);
    for (const render_stats::e_phase phase :
      {render_stats::phase_window, render_stats::phase_ui_record, render_stats::phase_ui_render}) {
        game_debug_show_property(render_stats::phase_name(phase), frame.phase_ms[phase], true);
    }
    ImGui::EndTable();

    ImGui::TreePop();
}

declare_console_command_p(ui_debug) {
    ui::imgui_debug_windows_t& windows = ui::imgui_debug_windows();
    const bstring128 what = args.next_str();
    if (what == "ids") {
        windows.id_stack = !windows.id_stack;
    } else if (what == "log") {
        windows.debug_log = !windows.debug_log;
    } else if (what == "off") {
        windows = {};
    } else {
        windows.metrics = !windows.metrics;
    }
}
