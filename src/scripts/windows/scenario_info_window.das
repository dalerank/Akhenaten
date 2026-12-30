module scenario_info_window

require window_base public
require math
require strings
require game/city/mission_info public

let ART_SIZE = int2(1024, 768)
let PANEL_LEFT = 545
let PANEL_WIDTH = 265
let PANEL_WRAP = 256
let LINE_STEP = 19
let BUTTON_BLOCK = 16
let DIFFICULTY_NAMES = fixed_array("very_easy", "easy", "normal", "hard", "very_hard")

struct ScenarioInfoWindow : WindowBase {
    art_scale : double
    goals_top : int

    function set_art(var ui : WindowParams; scale : double) {
        art_scale = scale
        ui {
            pos = (
                int(floor(double(sw(0) - int(double(ART_SIZE.x) * scale)) / 2.0lf)),
                int(floor(double(sh(0) - int(double(ART_SIZE.y) * scale)) / 2.0lf))
            )
            allow_rmb_goback = true

            Dummy background { size = self.scaled(int2(64, 48)) }
        }
    }

    function set_history_art(var ui : WindowParams) {
        ui {
            self.set_art(ui, max(double(sw(0)) / double(ART_SIZE.x), double(sh(0)) / double(ART_SIZE.y)))

            Background img_background {
                pack = Pack.unloaded
                id = 33
            }
        }
    }

    function scaled_px(value : int) : int {
        return int(floor(double(value) * art_scale + 0.5lf))
    }

    function scaled(value : int2) : int2 {
        return int2(self.scaled_px(value.x), self.scaled_px(value.y))
    }

    function centered(value, fixed_size : int) : int {
        let size = double(fixed_size)
        return int(floor(double(value) * art_scale + (size * art_scale - size) / 2.0lf + 0.5lf))
    }

    function slot(pos, fixed_size : int2) : int2 {
        return int2(self.centered(pos.x, fixed_size.x), self.centered(pos.y, fixed_size.y))
    }

    function button_size(width, height : int) : int2 {
        return int2(self.scaled_px(width) / BUTTON_BLOCK * BUTTON_BLOCK, height)
    }

    function panel_line(y, height : int; font : Font) : Text {
        return Text(pos = self.slot(int2(PANEL_LEFT, y), int2(0, height)),
            size = int2(self.scaled_px(PANEL_WIDTH), height), font = font)
    }

    function panel_header(y, height : int; font : Font; text : string = "") : Text {
        var header = self.panel_line(y, height, font)
        header.align = "center"
        header.text = text
        return header
    }

    function panel_block(y, height : int) : Text {
        return Text(pos = self.scaled(int2(PANEL_LEFT, y)), size = self.scaled(int2(PANEL_WIDTH, height)),
            wrap = self.scaled_px(PANEL_WRAP), font = Font.normal_black_on_dark, multiline = true, clip_area = true)
    }

    function add_map(var ui : WindowParams; minimap_pos, minimap_size : int2; list : ScrollableList) {
        ui {
            Dummy scenario_minimap {
                pos = self.scaled(minimap_pos)
                size = self.scaled(minimap_size)
                ondraw_event = "draw_minimap"
            }

            var files = list
            files.pos = self.scaled(int2(210, 360))
            files.size = self.scaled(int2(16, 15))
            files.view_items = int(14.0lf * art_scale)
            files.scrollbar_margin_x = 10
            files.onclick_event = "click_item"
            ui.add("scenario_map_list", files)

            ImageButton btn_start {
                pos = self.slot(int2(780, 582), int2(27))
                size = int2(27)
                pack = Pack.general
                id = 193
                offset = 4
            }
        }
    }

    function add_info(var ui : WindowParams; top, goals : int) {
        goals_top = goals
        let plain = Font.normal_black_on_dark
        let header = Font.normal_white_on_dark
        ui.add("info_hdr_mission", self.panel_header(top, 17, header, loc(MAP_TEXTS, 10)))
        ui.add("info_line_climate", self.panel_line(top + 20, 17, plain))
        ui.add("info_line_mapsize", self.panel_line(top + 40, 17, plain))
        ui.add("info_line_invasion", self.panel_line(top + 60, 17, plain))
        ui.add("info_line_start_region", self.panel_line(top + 80, 17, plain))
        ui.add("info_hdr_goals", self.panel_header(goals, 17, header, loc(MAP_TEXTS, 127)))
        ui.add("info_goals_body", self.panel_block(goals + 27, 130))
        ui.add("info_time_limit", self.panel_line(goals + 107, 17, Font.normal_yellow))
        ui.add("info_hdr_monuments", self.panel_header(goals + 100, 17, header, loc(41, 48)))
        ui.add("info_monuments_body", self.panel_block(goals + 117, 51))
    }

    function show_map() {
        ui_invalidate_minimap_preview_size(w.scenario_minimap.size)
        w.side_year.text = start_year_text()
    }

    function show_info(shown : bool) {
        for (name in fixed_array("info_hdr_mission", "info_line_climate", "info_line_mapsize", "info_line_invasion",
                "info_line_start_region", "info_goals_body")) {
            w.element(name).enabled = shown
        }
        w.info_line_climate.text = loc(MAP_TEXTS, 77 + scenario_climate())
        w.info_line_mapsize.text = loc(MAP_TEXTS, 121 + clamp((mission_map_width() - 50) / 30, 0, 4))
        w.info_line_invasion.text = loc(MAP_TEXTS, 112 + game_scenario_invasion_count() / 2)
        w.info_line_start_region.text = "{loc(MAP_TEXTS, 216)} {difficulty_name(game_difficulty())}"

        let has_goals = !city().open_play
        w.info_hdr_goals.enabled = shown && has_goals
        w.info_hdr_monuments.enabled = shown && has_goals
        w.info_monuments_body.enabled = shown && has_goals

        let header = w.info_hdr_goals.pos
        let goals = mission_goal_lines()
        w.info_goals_body.pos = header + int2(0, has_goals ? 27 : 8)
        w.info_goals_body.text = goals

        var line = w.info_goals_body.pos + int2(0, count_lines(goals) * LINE_STEP + 6)
        let time_limit = time_limit_text()
        w.info_time_limit.enabled = shown && !empty(time_limit)
        w.info_time_limit.text = time_limit
        if (!empty(time_limit)) {
            w.info_time_limit.pos = line
            line.y += LINE_STEP
        }
        w.info_hdr_monuments.pos = line
        w.info_monuments_body.pos = line + int2(0, 22)
        w.info_monuments_body.text = monument_goal_lines()
    }

    function on_draw_minimap() {
        let size = w.scenario_minimap.size
        ui_draw_minimap_preview_sized(w.scenario_minimap.screen_pos, size, size)
    }
}

function difficulty_name(level : int) : string {
    return loc("#difficulty_{DIFFICULTY_NAMES[clamp(level, 0, length(DIFFICULTY_NAMES) - 1)]}")
}

function count_lines(text : string) : int {
    var lines = 0
    for (symbol in text) {
        lines += symbol == '\n' ? 1 : 0
    }
    return lines
}
