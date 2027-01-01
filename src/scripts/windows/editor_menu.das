module editor_menu

require drop_menu

struct EditorMenuTab {
    text : string
    first : int
    count : int
}

struct EditorMenuItem {
    event : string
    text : string
}

let TABS = fixed_array(
    EditorMenuTab(text = "#top_menu_file", first = 0, count = 4),
    EditorMenuTab(text = "#top_menu_options", first = 4, count = 2),
    EditorMenuTab(text = "#top_menu_help", first = 6, count = 2),
    EditorMenuTab(text = "#top_menu_editor_resets", first = 8, count = 3),
    EditorMenuTab(text = "#top_menu_editor_empire", first = 11, count = 1)
)

let ITEMS = fixed_array(
    EditorMenuItem(event = "new_map", text = "#top_menu_editor_new_map"),
    EditorMenuItem(event = "load_map", text = "#top_menu_editor_load_map"),
    EditorMenuItem(event = "save_map", text = "#top_menu_editor_save_map"),
    EditorMenuItem(event = "exit", text = "#top_menu_editor_exit"),

    EditorMenuItem(event = "sound", text = "#top_menu_sound_settings"),
    EditorMenuItem(event = "speed", text = "#top_menu_speed_settings"),

    EditorMenuItem(event = "help", text = "#top_menu_help_item"),
    EditorMenuItem(event = "about", text = "#top_menu_about"),

    EditorMenuItem(event = "herds", text = "#top_menu_editor_clear_herds"),
    EditorMenuItem(event = "fish", text = "#top_menu_editor_clear_fish"),
    EditorMenuItem(event = "invasions", text = "#top_menu_editor_clear_invasions"),

    EditorMenuItem(event = "choose", text = "#top_menu_editor_empire_choose")
)

let ITEMS_TOP = 32
let BAR_BLOCK_WIDTH = 24
let BAR_BLOCKS = 8
let MAP_SIZES_GROUP = 33
let MAP_SIZES = 7
let LAST_MAP_SIZE = 5

[window(kind=modal_window, name=top_menu_editor_submenu)]
struct EditorMenu : DropMenu {
    function section() : string {
        return "top_menu_editor_submenu"
    }

    function draw_bar() {
        self.forget_closed()
        let bar_image = image_id(Pack.general, 11, 0)
        for (i in range((sw(0) + BAR_BLOCK_WIDTH - 1) / BAR_BLOCK_WIDTH)) {
            ui_draw_texture(int2(i * BAR_BLOCK_WIDTH, 0), bar_image + i % BAR_BLOCKS)
        }

        var names : array<string>
        for (tab in TABS) {
            names.push(loc(tab.text))
        }
        self.place_headers(names, Font.normal_yellow)
        self.show_hand()
        let focused = opened != CLOSED ? opened : self.hovered_header()
        for (name, span, tab in names, headers, count()) {
            ui_draw_label(name, int2(span.x, MENU_HEADER_POS.y),
                int(tab == focused ? Font.normal_yellow : Font.normal_black_on_light))
        }
    }

    function handle_bar() {
        self.forget_closed()
        let tab = self.hovered_header()
        if (tab != CLOSED && mouse_released(MOUSE_LEFT)) {
            self.open(tab)
        } else {
            ui_widget_sidebar_editor_handle_mouse()
        }
    }

    function draw_background() {
        ui_window_editor_map_draw_all()
    }

    function draw() {
        if (opened == CLOSED) {
            return
        }
        let tab = TABS[opened]
        var texts : array<string>
        for (i in range(tab.first, tab.first + tab.count)) {
            texts.push(loc(ITEMS[i].text))
        }
        let row = self.draw_rows(texts, ITEMS_TOP)
        if (row >= 0) {
            w.fire(ITEMS[tab.first + row].event)
        }
    }

    function open_window(id : string) {
        self.dismiss()
        window_show_by_id("window_editor_map")
        window_show_by_id(id)
    }

    function on_new_map() {
        self.dismiss()
        w.pick_from_list(int2(50), MAP_SIZES_GROUP, MAP_SIZES, "map_size_selected")
    }

    function on_map_size_selected(value : int) {
        self.clear()
        if (value >= 0 && value <= LAST_MAP_SIZE) {
            game_editor_create_scenario(value)
            window_show_by_id("window_editor_map")
        } else {
            window_go_back()
        }
    }

    function on_load_map() {
        self.open_window("file_dialog_load_scenario")
    }

    function on_save_map() {
        self.open_window("file_dialog_save_scenario")
    }

    function on_exit() {
        self.dismiss()
        window_show_by_id("window_editor_map")
        if (scenario_is_saved()) {
            game_exit_editor()
        } else {
            w.ask_yesno("#popup_dialog_quit_without_saving", "leave_editor")
        }
    }

    function on_leave_editor() {
        game_exit_editor()
    }

    function on_sound() {
        self.open_window("sound_options_window")
    }

    function on_speed() {
        self.open_window("speed_options_window")
    }

    function on_help() {
        self.dismiss()
        ui_window_message_dialog_editor("message_dialog_editor_help")
    }

    function on_about() {
        self.dismiss()
        ui_window_message_dialog_editor("message_dialog_editor_about")
    }

    function on_herds() {
        scenario_editor_clear_predator_herd_points()
        self.dismiss()
    }

    function on_fish() {
        scenario_editor_clear_fishing_points()
        self.dismiss()
    }

    function on_invasions() {
        scenario_editor_clear_invasion_points()
        self.dismiss()
    }

    function on_choose() {
        self.dismiss()
        ui_window_editor_empire_show()
    }

    function on_event_load_scenario() {
        if (ui_window_is("window_editor_map")) {
            window_show_by_id("file_dialog_load_scenario")
        }
    }

    function on_event_save_scenario() {
        if (ui_window_is("window_editor_map")) {
            window_show_by_id("file_dialog_save_scenario")
        }
    }
}

function editor_menu() : EditorMenu? {
    return window_object("top_menu_editor_submenu", type<EditorMenu>)
}
