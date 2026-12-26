module player_windows

require window_base
require strings

let EGYPTIAN_NAMES_GROUP = 151
let EGYPTIAN_NAMES_MAX = 256

function trim_name(name : string) : string {
    var length = length(name)
    while (length > 0 && character_at(name, length - 1) == ' ') {
        length--
    }
    return slice(name, 0, length)
}

function skip_digits(text : string; from : int) : int {
    var at = from
    while (at < length(text) && is_number(character_at(text, at))) {
        at++
    }
    return at
}

function is_missing_loc(text : string) : bool {
    if (empty(text)) {
        return true
    }
    if (character_at(text, 0) != '#') {
        return false
    }
    let dot = skip_digits(text, 1)
    if (dot == 1 || dot >= length(text) || character_at(text, dot) != '.') {
        return false
    }
    let stop = skip_digits(text, dot + 1)
    return stop > dot + 1 && stop == length(text)
}

[window(kind=window)]
struct WindowNewCareer : WindowBase {
    function config(var p : WindowParams) {
        p.pos = int2(sw(-px(24)) / 2, sh(-px(22)) / 2)
        p.allow_rmb_goback = true
        p.add("background_image", Background(pack = Pack.unloaded, id = 31))
        p.add("background", OuterPanel(size = int2(24, 22)))
        p.add("title", TextCenter(pos = int2(0, 12), size = int2(px(24), 20), font = Font.large_black_on_light,
            text = loc(31, 0)))
        p.add("player_name", Input(margin = Margin(left = 32, top = 48), size = int2(20, 2), onaccept_event = "ok"))
        p.add("names_title", Text(pos = int2(32, 84), text = loc(13, 8), font = Font.normal_black_on_light))
        p.add("name_list", ScrollableList(margin = Margin(left = 16, top = 104), size = int2(20, 12), view_items = 11,
            draw_scrollbar_always = true, onclick_event = "pick_name", ondoubleclick_event = "pick_name_ok"))
        p.add("btn_back", Button(margin = Margin(left = 31, top = 312), size = int2(px(9), 26), text = loc(12, 0)))
        p.add("btn_ok", Button(margin = Margin(centerx = 16, top = 312), size = int2(px(9), 26), text = loc(13, 5),
            onclick_event = "ok"))
    }

    function init() {
        scenario_init()
        forget_previous_mission()
        let current = dynasty_name()
        let suggested = loc(9, 5)
        w.player_name.value = !empty(current) ? current : is_missing_loc(suggested) ? "Your Name Here" : suggested

        w.name_list.clear_items()
        for (i in range(EGYPTIAN_NAMES_MAX)) {
            let name = loc(EGYPTIAN_NAMES_GROUP, i)
            if (is_missing_loc(name)) {
                break
            }
            w.name_list.add_item(name, i)
        }
    }

    function on_pick_name(text : string) {
        let name = trim_name(text)
        if (!empty(name)) {
            w.player_name.value = name
        }
    }

    function on_pick_name_ok(text : string) {
        self.on_pick_name(text)
        self.on_ok()
    }

    function on_ok() {
        let name = trim_name(w.player_name.value)
        if (empty(name)) {
            ui_dialog_show_ok(loc("#popup_dialog_no_player_name"), loc(5, 96))
            return
        }
        set_game_option_text("gameopt_player_name", name)
        game_player_data_new(name)
        window_go_back()
    }

    function on_btn_back() {
        window_go_back()
    }
}

[window(kind=window)]
struct WindowPlayerSelection : WindowBase {
    need_refresh : bool

    function config(var p : WindowParams) {
        p.pos = int2(sw(-px(24)) / 2, sh(-px(21)) / 2)
        p.allow_rmb_goback = true
        p.add("background_image", Background(pack = Pack.unloaded, id = 29))
        p.add("background", OuterPanel(size = int2(24, 21)))
        p.add("title", TextCenter(pos = int2(0, 16), size = int2(px(24), 20), font = Font.large_black_on_light,
            text = loc(292, 3)))
        p.add("player_list", ScrollableList(margin = Margin(left = 16, top = 52), size = int2(20, 13),
            files_dir = "Save/", file_ext = "folders", use_file_finder = true, view_items = 12,
            draw_scrollbar_always = true, onclick_event = "click_item", ondoubleclick_event = "doubleclick_item"))
        self.add_button(p, "btn_new", int2(16, 266), 126, 0)
        self.add_button(p, "btn_delete", int2(146, 266), 126, 1)
        self.add_button(p, "btn_proceed", int2(278, 266), 86, 2)
        self.add_button(p, "btn_back", int2(64, 296), 256, 4)
    }

    function add_button(var p : WindowParams; name : string; at : int2; width, text_id : int) {
        p.add(name, Button(margin = Margin(left = at.x, top = at.y), size = int2(width, 25), text = loc(292, text_id)))
    }

    function init() {
        log_marker("window_show:window_player_selection")
        need_refresh = true
    }

    function on_restore() {
        need_refresh = true
    }

    function draw() {
        if (need_refresh) {
            self.refresh_list()
        }
    }

    function refresh_list() {
        need_refresh = false
        let previous = dynasty_name()
        w.player_list.refresh_files()
        if (!empty(previous)) {
            w.player_list.select_item(previous)
        }

        let count = w.player_list.items_count
        if (count == 1) {
            w.player_list.select_index(0)
            let name = w.player_list.selected_item(0)
            if (!empty(name)) {
                self.select_player(name)
            }
        } elif (count == 0 || empty(previous) || to_lower(w.player_list.selected_item(0)) != to_lower(previous)) {
            self.select_player("")
        }
    }

    function select_player(name : string) {
        set_game_option_text("gameopt_player_name", name)
    }

    function has_player() : bool {
        if (empty(dynasty_name())) {
            ui_dialog_show_ok("#popup_dialog_no_dynasty", "")
            return false
        }
        return true
    }

    function on_click_item(text : string) {
        self.select_player(text)
    }

    function on_doubleclick_item() {
        self.on_btn_proceed()
    }

    function on_btn_new() {
        emit(event_show_window(id = "window_new_career"))
    }

    function on_btn_delete() {
        if (self.has_player()) {
            w.ask_yesno("#popup_dialog_delete_dynasty", "delete_player")
        }
    }

    function on_delete_player() {
        game_delete_player(dynasty_name())
        need_refresh = true
    }

    function on_btn_proceed() {
        if (self.has_player()) {
            emit(event_show_window(id = "window_dinasty_menu"))
        }
    }

    function on_btn_back() {
        window_go_back()
    }
}
