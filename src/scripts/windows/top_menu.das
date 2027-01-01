module top_menu

require drop_menu
require advisors
require game/app/exit_flow

enum TopMenuTab {
    file
    settings
    help
    advisors
    debug
    debug_render
}

struct TopMenuHeader {
    text : string
    tooltip : string
}

struct TopMenuItem {
    tab : TopMenuTab
    event : string
    text : string
    advisor : Advisor = Advisor.none
}

struct TopMenuStatus {
    right : int
    size : int2
}

let HEADERS = fixed_array(
    TopMenuHeader(text = "#top_menu_file", tooltip = "#top_menu_file_tooltip"),
    TopMenuHeader(text = "#top_menu_options", tooltip = "#top_menu_options_tooltip"),
    TopMenuHeader(text = "#top_menu_help", tooltip = "#top_menu_help_tooltip"),
    TopMenuHeader(text = "#top_menu_overseers", tooltip = "#top_menu_overseers_tooltip"),
    TopMenuHeader(text = "#top_menu_debug"),
    TopMenuHeader(text = "#top_menu_debug_render")
)

let ITEMS = fixed_array(
    TopMenuItem(tab = TopMenuTab.file, event = "new_game", text = "#top_menu_new_game"),
    TopMenuItem(tab = TopMenuTab.file, event = "replay_map", text = "#replay_mission"),
    TopMenuItem(tab = TopMenuTab.file, event = "load_game", text = "#top_menu_load_game"),
    TopMenuItem(tab = TopMenuTab.file, event = "save_game", text = "#top_menu_save_game"),
    TopMenuItem(tab = TopMenuTab.file, event = "delete_game", text = "#top_menu_delete_game"),
    TopMenuItem(tab = TopMenuTab.file, event = "exit_game", text = "#top_menu_exit_game"),

    TopMenuItem(tab = TopMenuTab.settings, event = "display_options", text = "#top_menu_display_settings"),
    TopMenuItem(tab = TopMenuTab.settings, event = "sound_options", text = "#top_menu_sound_settings"),
    TopMenuItem(tab = TopMenuTab.settings, event = "speed_options", text = "#top_menu_speed_settings"),
    TopMenuItem(tab = TopMenuTab.settings, event = "pyramid_speedup"),
    TopMenuItem(tab = TopMenuTab.settings, event = "difficulty_options", text = "#top_menu_difficulty"),
    TopMenuItem(tab = TopMenuTab.settings, event = "popup_messages", text = "#top_menu_popup_messages"),
    TopMenuItem(tab = TopMenuTab.settings, event = "cities_options"),
    TopMenuItem(tab = TopMenuTab.settings, event = "autosave_options"),
    TopMenuItem(tab = TopMenuTab.settings, event = "autosave_slots"),
    TopMenuItem(tab = TopMenuTab.settings, event = "hotkeys_options", text = "#TR_BUTTON_CONFIGURE_HOTKEYS"),
    TopMenuItem(tab = TopMenuTab.settings, event = "enhanced_options", text = "#TR_CONFIG_TITLE"),

    TopMenuItem(tab = TopMenuTab.help, event = "help", text = "#top_menu_help_item"),
    TopMenuItem(tab = TopMenuTab.help, event = "mouse"),
    TopMenuItem(tab = TopMenuTab.help, event = "warnings"),
    TopMenuItem(tab = TopMenuTab.help, event = "about", text = "#top_menu_about"),

    TopMenuItem(tab = TopMenuTab.advisors, text = "#top_menu_advisor_labor", advisor = Advisor.labor),
    TopMenuItem(tab = TopMenuTab.advisors, text = "#top_menu_advisor_military", advisor = Advisor.military),
    TopMenuItem(tab = TopMenuTab.advisors, text = "#top_menu_advisor_imperial", advisor = Advisor.kingdom),
    TopMenuItem(tab = TopMenuTab.advisors, text = "#top_menu_advisor_ratings", advisor = Advisor.ratings),
    TopMenuItem(tab = TopMenuTab.advisors, text = "#top_menu_advisor_trade", advisor = Advisor.trade),
    TopMenuItem(tab = TopMenuTab.advisors, text = "#top_menu_advisor_population", advisor = Advisor.population),
    TopMenuItem(tab = TopMenuTab.advisors, text = "#top_menu_advisor_health", advisor = Advisor.health),
    TopMenuItem(tab = TopMenuTab.advisors, text = "#top_menu_advisor_education", advisor = Advisor.education),
    TopMenuItem(tab = TopMenuTab.advisors, text = "#top_menu_advisor_entertainment",
        advisor = Advisor.entertainment),
    TopMenuItem(tab = TopMenuTab.advisors, text = "#top_menu_advisor_religion", advisor = Advisor.religion),
    TopMenuItem(tab = TopMenuTab.advisors, text = "#top_menu_advisor_financial", advisor = Advisor.financial),
    TopMenuItem(tab = TopMenuTab.advisors, text = "#top_menu_advisor_chief", advisor = Advisor.chief),

    TopMenuItem(tab = TopMenuTab.debug, event = "properties"),
    TopMenuItem(tab = TopMenuTab.debug, event = "terrain_paint"),
    TopMenuItem(tab = TopMenuTab.debug, event = "das_debugger"),
    TopMenuItem(tab = TopMenuTab.debug, event = "mcp"),
    TopMenuItem(tab = TopMenuTab.debug, event = "das_profiler"),
    TopMenuItem(tab = TopMenuTab.debug, event = "perfmon"),
    TopMenuItem(tab = TopMenuTab.debug, event = "memorymon"),
    TopMenuItem(tab = TopMenuTab.debug, event = "make_screenshot", text = "#TR_HOTKEY_SAVE_SCREENSHOT"),
    TopMenuItem(tab = TopMenuTab.debug, event = "make_full_screenshot", text = "#TR_HOTKEY_SAVE_CITY_SCREENSHOT"),
    TopMenuItem(tab = TopMenuTab.debug, event = "write_video"),
    TopMenuItem(tab = TopMenuTab.debug, event = "show_console", text = "#top_menu_cheat_console"),

    TopMenuItem(tab = TopMenuTab.debug_render, event = "buildings")
)

let TOUCH_MARGIN = 10
let STATUS_GAP = 16
let ITEMS_TOP = 34
let BLOCK_OVERLAP = 158
let STATUS_SIZE = int2(117, 20)
let ARROW_SIZE = int2(14, 24)
let DATE = TopMenuStatus(right = -110, size = STATUS_SIZE)
let POPULATION = TopMenuStatus(right = -310, size = STATUS_SIZE)
let FUNDS = TopMenuStatus(right = -440, size = STATUS_SIZE)
let ROTATE = fixed_array(
    TopMenuStatus(right = -160, size = ARROW_SIZE),
    TopMenuStatus(right = -174, size = ARROW_SIZE),
    TopMenuStatus(right = -144, size = ARROW_SIZE)
)
let ROTATE_IMAGE_RIGHT = -170
let AUTOSAVE_SLOTS = fixed_array(1, 3, 5, 10)

[window(kind=modal_window, name=top_menu_submenu)]
struct TopMenu : DropMenu {
    rotate_hover : int
    status_shift : int

    function section() : string {
        return "top_menu_submenu"
    }

    function on_event_level_post_load() {
        self.clear()
    }

    function on_event_show_main_menu() {
        self.clear()
    }

    function draw_all() {
        self.draw_bar()
        self.draw_over_bar()
    }

    function draw_bar() {
        self.forget_closed()
        self.place_status()
        let bar_image = image_id(Pack.general, 121, 8)
        let width = image_size(bar_image).x
        let step = width - BLOCK_OVERLAP
        if (step <= 0) {
            return
        }
        let sidebar = ui_widget_sidebar_city_offset_x()
        for (i in range((2 * sw(0) - sidebar + step - 1) / step)) {
            ui_draw_texture(int2(sidebar - sw(0) + i * step, 0), bar_image)
        }
        ui_draw_texture(int2(sidebar - step, 0), bar_image)
        ui_draw_texture(int2(sw(ROTATE_IMAGE_RIGHT) + status_shift, 0), image_id(Pack.general, 136, 72 + rotate_hover))
    }

    function place_status() {
        var names : array<string>
        for (header in HEADERS) {
            names.push(loc(header.text))
        }
        let right = self.place_headers(names, highlights() ? Font.normal_yellow : Font.normal_black_on_light)
        status_shift = max(0, right + STATUS_GAP - sw(FUNDS.right))
    }

    function hovered_header() : int {
        let touch = platform_is_android() || mouse_is_touch()
        return self.header_at_mouse(touch ? 12 : 6, MENU_BAR_HEIGHT + (touch ? TOUCH_MARGIN : 0))
    }

    function draw_over_bar() {
        self.draw_headers()
        self.draw_status()
    }

    function draw_headers() {
        self.show_hand()
        let focused = opened != CLOSED ? opened : self.hovered_header()
        for (header, span, tab in HEADERS, headers, count()) {
            let font = tab == focused && highlights() ? Font.normal_yellow : Font.normal_black_on_light
            ui_draw_label(loc(header.text), int2(span.x, MENU_HEADER_POS.y), int(font))
        }
        if (opened == CLOSED && focused != CLOSED && !empty(HEADERS[focused].tooltip)) {
            ui_set_tooltip(loc(HEADERS[focused].tooltip))
        }
    }

    function status_pos(status : TopMenuStatus) : int2 {
        return int2(sw(status.right) + status_shift, MENU_HEADER_POS.y)
    }

    function hovers(status : TopMenuStatus) : bool {
        return mouse_in(self.status_pos(status), status.size)
    }

    function draw_status() {
        rotate_hover = 0
        for (arrow, i in ROTATE, count(1)) {
            if (self.hovers(arrow)) {
                rotate_hover = i
                ui_cursor(CursorLook.hand)
            }
        }
        if (self.hovers(DATE)) {
            ui_set_tooltip(loc("#top_menu_date_tooltip"))
        } elif (self.hovers(POPULATION)) {
            ui_set_tooltip(loc("#top_menu_population_tooltip"))
        } elif (self.hovers(FUNDS)) {
            ui_set_tooltip(loc("#top_menu_funds_tooltip"))
        }
        let treasury = city_finance_treasury()
        let plain = int(Font.normal_black_on_light)
        ui_draw_label(date_text(), self.status_pos(DATE), plain)
        ui_draw_label("{loc("#top_menu_population")} {city_population()}", self.status_pos(POPULATION), plain)
        ui_draw_label("{loc("#top_menu_funds")} {treasury}", self.status_pos(FUNDS),
            treasury >= 0 ? plain : int(Font.normal_yellow))
    }

    function handle_bar() : bool {
        if (screen_city_captures_input()) {
            return false
        }
        if (self.handle_status()) {
            return true
        }
        let tab = self.hovered_header()
        if (tab == CLOSED || !mouse_released(MOUSE_LEFT)) {
            return false
        }
        self.open(tab)
        return true
    }

    function handle_status() : bool {
        if (mouse_released(MOUSE_LEFT)) {
            if (self.hovers(ROTATE[0])) {
                emit(event_rotate_map_reset(value = 0))
                return true
            }
            if (self.hovers(ROTATE[1])) {
                emit(event_rotate_map(value = int(HotkeyAction.rotate_map_left)))
                return true
            }
            if (self.hovers(ROTATE[2])) {
                emit(event_rotate_map(value = int(HotkeyAction.rotate_map_right)))
                return true
            }
        }
        if (mouse_released(MOUSE_RIGHT)) {
            let topic = (
                self.hovers(DATE) ? "date_display"
                : self.hovers(POPULATION) ? "population_display"
                : self.hovers(FUNDS) ? "money_display_window"
                : ""
            )
            if (!empty(topic)) {
                ui_window_message_dialog_show("message_game_control_{topic}")
                return true
            }
        }
        return false
    }

    function draw_background() {
        ui_window_city_draw_panels()
        self.draw_all()
        ui_window_city_draw()
        ui_widget_sidebar_city_draw_foreground()
    }

    function draw() {
        if (opened == CLOSED) {
            return
        }
        var shown : array<int>
        var texts : array<string>
        for (item, i in ITEMS, count()) {
            if (self.shows(item)) {
                shown.push(i)
                texts.push(item_text(item))
            }
        }
        let row = self.draw_rows(texts, ITEMS_TOP)
        if (row >= 0) {
            self.choose(ITEMS[shown[row]])
        }
    }

    function shows(item : TopMenuItem) : bool {
        return (
            int(item.tab) != opened ? false
            : item.event == "new_game" ? !game_feature.gameui_hide_new_game_top_menu
            : item.event == "display_options" ? !game_is_fullscreen_only() || platform_is_android()
            : item.event == "das_debugger" ? game_das_debugger_available()
            : item.event == "mcp" ? game_mcp_available()
            : item.event == "perfmon" || item.event == "memorymon" ? game_monitors_available()
            : item.event == "write_video" ? video_capture_available()
            : true
        )
    }

    function choose(item : TopMenuItem) {
        if (item.advisor != Advisor.none) {
            self.dismiss()
            show_advisor(item.advisor)
        } else {
            w.fire(item.event)
        }
    }

    function open_window(id : string) {
        self.dismiss()
        emit(event_show_window(id = id))
    }

    function on_new_game() {
        self.dismiss()
        w.ask_yesno("#popup_dialog_quit", "leave_for_new_game")
    }

    function on_leave_for_new_game() {
        ui_city_planner_reset()
        game_undo_disable()
        game_set_mission_options_locked(false)
        window_show_by_id("window_main_menu")
        window_show_by_id("window_player_selection")
        window_show_by_id("window_dinasty_menu")
    }

    function on_replay_map() {
        self.dismiss()
        w.ask_yesno("#replay_mission", "replay_confirmed")
    }

    function on_replay_confirmed() {
        ui_city_planner_reset()
        let mode = mission().mode
        if (mode == ScenarioMode.custom_map) {
            if (game_load_map(scenario_name(), 0)) {
                game_start_loaded_file()
            } else {
                ui_window_city_show()
            }
            return
        }
        self.clear()
        forget_previous_mission()
        if (mode != ScenarioMode.selected) {
            game_load_mission(mission().id, 1)
            return
        }
        game_load_mission(mission().id, 0)
        mission().mode = ScenarioMode.selected
        game_start_loaded_file()
    }

    function on_load_game() {
        self.dismiss()
        if (game_feature.gameopt_ironwill) {
            city_show_warning("#ironwill_load_blocked")
            return
        }
        ui_city_planner_reset()
        ui_window_city_show()
        window_show_by_id("file_dialog_load")
    }

    function on_save_game() {
        self.dismiss()
        if (game_feature.gameopt_ironwill) {
            city_show_warning("#ironwill_save_blocked")
            return
        }
        ui_window_city_show()
        window_show_by_id("file_dialog_save")
    }

    function on_delete_game() {
        self.dismiss()
        ui_window_city_show()
        window_show_by_id("file_dialog_delete")
    }

    function on_exit_game() {
        self.dismiss()
        confirm_exit_to_main_menu()
    }

    function on_display_options() {
        self.open_window("display_options_window")
    }

    function on_sound_options() {
        self.open_window("sound_options_window")
    }

    function on_speed_options() {
        self.open_window("speed_options_window")
    }

    function on_pyramid_speedup() {
        toggle("gameopt_pyramid_speedup")
    }

    function on_difficulty_options() {
        self.open_window("difficulty_options_window")
    }

    function on_popup_messages() {
        self.open_window("popup_messages_window")
    }

    function on_cities_options() {
        toggle("gameui_empire_city_old_names")
    }

    function on_autosave_options() {
        toggle("gameopt_monthly_autosave")
    }

    function on_autosave_slots() {
        let current = autosave_slots()
        for (slots in AUTOSAVE_SLOTS) {
            if (slots > current) {
                set_game_option("gameopt_autosave_slots", float(slots))
                return
            }
        }
        set_game_option("gameopt_autosave_slots", float(AUTOSAVE_SLOTS[0]))
    }

    function on_hotkeys_options() {
        self.open_window("window_hotkey_config")
    }

    function on_enhanced_options() {
        self.open_window("window_features")
    }

    function on_help() {
        self.dismiss()
        ui_window_message_dialog("message_table_of_contents")
    }

    function on_mouse() {
        set_game_option("gameopt_tooltips_mode", float((int(game_option("gameopt_tooltips_mode")) + 1) % 3))
    }

    function on_warnings() {
        toggle("gameopt_warnings")
    }

    function on_about() {
        self.dismiss()
        ui_window_message_dialog("message_dialog_about")
    }

    function on_properties() {
        game_set_debug_properties(!game_debug_properties())
        self.dismiss()
    }

    function on_terrain_paint() {
        game_set_debug_terrain_paint(!game_debug_terrain_paint())
        if (!game_debug_terrain_paint()) {
            editor_tool_deactivate()
        }
        self.dismiss()
    }

    function on_das_debugger() {
        game_set_das_debugger(!game_das_debugger())
        self.dismiss()
    }

    function on_mcp() {
        game_set_mcp(!game_mcp())
        self.dismiss()
    }

    function on_das_profiler() {
        game_set_das_profiler(!game_das_profiler())
        self.dismiss()
    }

    function on_perfmon() {
        game_set_perfmon(!game_perfmon())
        self.dismiss()
    }

    function on_memorymon() {
        game_set_memorymon(!game_memorymon())
        self.dismiss()
    }

    function on_make_screenshot() {
        self.dismiss()
        game_save_screenshot(SCREENSHOT_DISPLAY)
    }

    function on_make_full_screenshot() {
        self.dismiss()
        game_save_screenshot(SCREENSHOT_FULL_CITY)
    }

    function on_write_video() {
        self.dismiss()
        emit(event_video_capture_toggle(reserved = 0))
    }

    function on_show_console() {
        self.dismiss()
        window_show_cheat_console(true)
    }

    function on_buildings() {
        game_set_debug_render_mode_name(game_debug_render_mode_name() == "building" ? "" : "building")
    }
}

function top_menu() : TopMenu? {
    return window_object("top_menu_submenu", type<TopMenu>)
}

function draw_top_menu() {
    var menu = top_menu()
    if (menu != null) {
        menu.draw_all()
    }
}

function highlights() : bool {
    return game_feature.gameui_highlight_top_menu_hover
}

function toggle(option : string) {
    set_feature_enabled(option, !feature_enabled(option))
}

function autosave_slots() : int {
    return clamp(int(game_option("gameopt_autosave_slots") + .5), 1, 10)
}

function date_text() : string {
    let month = month_text(city().month)
    let year = city().year
    if (year < 0) {
        return "{month} {-year} {loc("#BC")}"
    }
    return game_locale_year_before_ad() != 0 ? "{month} {year} {loc("#AD")}" : "{month} {loc("#AD")} {year}"
}

function on_or_off(text : string; on : bool) : string {
    return loc("{text}_{on ? "on" : "off"}")
}

function option_text(text, option : string) : string {
    return on_or_off(text, feature_enabled(option))
}

function item_text(item : TopMenuItem) : string {
    let event = item.event
    return (
        !empty(item.text) ? loc(item.text)
        : event == "pyramid_speedup" ? option_text("#top_menu_pyramid_speedup", "gameopt_pyramid_speedup")
        : event == "cities_options" ? loc(game_feature.gameui_empire_city_old_names ? "#top_menu_cities_egyptian"
            : "#top_menu_cities_classical")
        : event == "autosave_options" ? option_text("#monthly_autosave", "gameopt_monthly_autosave")
        : event == "autosave_slots" ? "{loc("#autosave_slots")}: {autosave_slots()}"
        : event == "mouse" ? loc(fixed_array("#top_menu_mouse_help_off", "#top_menu_mouse_help_some",
            "#top_menu_mouse_help_full")[clamp(int(game_option("gameopt_tooltips_mode")), 0, 2)])
        : event == "warnings" ? option_text("#top_menu_warnings", "gameopt_warnings")
        : event == "properties" ? on_or_off("#top_menu_properties", game_debug_properties())
        : event == "terrain_paint" ? on_or_off("#top_menu_terrain_paint", game_debug_terrain_paint())
        : event == "das_debugger" ? on_or_off("#top_menu_das_debugger", game_das_debugger())
        : event == "mcp" ? on_or_off("#top_menu_mcp", game_mcp())
        : event == "das_profiler" ? on_or_off("#top_menu_das_profiler", game_das_profiler())
        : event == "perfmon" ? on_or_off("#top_menu_perfmon", game_perfmon())
        : event == "memorymon" ? on_or_off("#top_menu_memorymon", game_memorymon())
        : event == "write_video" ? on_or_off("#top_menu_write_video", video_capture_active())
        : on_or_off("#top_menu_buildings", game_debug_render_mode_name() == "building")
    )
}
