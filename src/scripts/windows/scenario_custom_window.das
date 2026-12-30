module scenario_custom_window

require scenario_info_window
require file_dialogs

[window(kind=window, name=window_scenario_selection_custom)]
struct ScenarioCustomWindow : ScenarioInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            self.set_art(ui, 1.0lf)

            Image img_custom {
                pack = Pack.unloaded
                id = 32
            }

            self.add_map(ui, int2(270, 179), int2(181, 140), ScrollableList(use_file_finder = true, files_dir = "Maps/",
                file_ext = "map"))
            var title = self.panel_header(162, 36, Font.large_black_on_dark)
            title.clip_area = true
            ui.add("side_mission_title", title)
            ui.add("side_subtitle", self.panel_header(200, 20, Font.normal_white_on_dark))
            ui.add("side_year", self.panel_header(225, 17, Font.normal_black_on_dark))
            self.add_info(ui, 252, 347)
        }
    }

    function init() {
        mission().mode = ScenarioMode.custom_map
        w.scenario_map_list.change_file_path("Maps/", "map")
        w.scenario_map_list.refresh_files()
        if (w.scenario_map_list.items_count > 0) {
            w.scenario_map_list.select_index(0)
            self.on_click_item(w.scenario_map_list.selected_item(0))
        }
    }

    function on_click_item(text : string) {
        if (empty(text)) {
            return
        }
        game_load_map("{without_extension(text, "map")}.map", 0)
        w.side_mission_title.text = map_title(game_session_last_loaded_mission())
        w.side_subtitle.text = mission().subtitle
        self.show_map()
        self.show_info(true)
    }

    function on_btn_start() {
        if (!empty(game_session_last_loaded_mission())) {
            game_start_loaded_file()
        }
    }
}

function map_title(path : string) : string {
    return without_extension(slice(path, max(rfind(path, "/"), rfind(path, "\\")) + 1), "map")
}
