module hotkey_windows

require modal_window
require strings

let VISIBLE_ROWS = 14
let ROW_HEIGHT = 24

struct HotkeyRow {
    header : bool
    action : HotkeyAction
    text : string
}

struct Hotkey {
    action : HotkeyAction
    keys : int4
}

let ARROWS = fixed_array(HotkeyAction.arrow_up, HotkeyAction.arrow_down, HotkeyAction.arrow_left,
    HotkeyAction.arrow_right)

let GLOBAL = fixed_array(HotkeyAction.toggle_fullscreen, HotkeyAction.center_window, HotkeyAction.save_screenshot,
    HotkeyAction.save_city_screenshot, HotkeyAction.load_file, HotkeyAction.save_file, HotkeyAction.quicksave,
    HotkeyAction.quickload)

let CITY = fixed_array(HotkeyAction.increase_game_speed, HotkeyAction.decrease_game_speed, HotkeyAction.toggle_pause,
    HotkeyAction.cycle_legion, HotkeyAction.rotate_map_left, HotkeyAction.rotate_map_right,
    HotkeyAction.rotate_map_north, HotkeyAction.rotate_building)

let BUILD = fixed_array(HotkeyAction.copy_build, HotkeyAction.build_clear_land, HotkeyAction.build_vacant_house,
    HotkeyAction.build_road, HotkeyAction.build_plaza, HotkeyAction.build_gardens, HotkeyAction.build_firehouse,
    HotkeyAction.build_architect, HotkeyAction.build_apothecary, HotkeyAction.build_granary,
    HotkeyAction.build_storage_yard, HotkeyAction.build_bazaar, HotkeyAction.build_wall, HotkeyAction.build_gatehouse,
    HotkeyAction.build_waterlift, HotkeyAction.build_canal, HotkeyAction.build_water_supply,
    HotkeyAction.build_roadblock)

let ADVISORS = fixed_array(HotkeyAction.show_advisor_labor, HotkeyAction.show_advisor_military,
    HotkeyAction.show_advisor_kingdome, HotkeyAction.show_advisor_ratings, HotkeyAction.show_advisor_trade,
    HotkeyAction.show_advisor_population, HotkeyAction.show_advisor_health, HotkeyAction.show_advisor_education,
    HotkeyAction.show_advisor_entertainment, HotkeyAction.show_advisor_religion, HotkeyAction.show_advisor_financial,
    HotkeyAction.show_advisor_chief, HotkeyAction.show_advisor_monuments, HotkeyAction.show_advisor_housing)

let OVERLAYS = fixed_array(HotkeyAction.toggle_overlay, HotkeyAction.show_overlay_water,
    HotkeyAction.show_overlay_fire, HotkeyAction.show_overlay_damage, HotkeyAction.show_overlay_crime,
    HotkeyAction.show_overlay_problems, HotkeyAction.show_overlay_tax_income, HotkeyAction.show_overlay_malaria_risk,
    HotkeyAction.show_overlay_disease, HotkeyAction.show_overlay_hide_cliffs, HotkeyAction.toggle_flat_buildings)

let BOOKMARKS = fixed_array(HotkeyAction.go_to_bookmark_1, HotkeyAction.go_to_bookmark_2,
    HotkeyAction.go_to_bookmark_3, HotkeyAction.go_to_bookmark_4, HotkeyAction.set_bookmark_1,
    HotkeyAction.set_bookmark_2, HotkeyAction.set_bookmark_3, HotkeyAction.set_bookmark_4)

let MILITARY = fixed_array(HotkeyAction.legion_charge, HotkeyAction.legion_return_to_fort,
    HotkeyAction.legion_hold_loose, HotkeyAction.legion_mop_up, HotkeyAction.legion_engage,
    HotkeyAction.legion_toggle_layout, HotkeyAction.legion_hold_tight, HotkeyAction.transport_hold,
    HotkeyAction.transport_evade, HotkeyAction.transport_to_legion, HotkeyAction.transport_repair,
    HotkeyAction.transport_return, HotkeyAction.warship_hold, HotkeyAction.warship_patrol, HotkeyAction.warship_hunt,
    HotkeyAction.warship_repair, HotkeyAction.warship_return)

let EDITOR = fixed_array(HotkeyAction.editor_toggle_battle_info)

function add_group(var rows : array<HotkeyRow>; name : string; actions : HotkeyAction[]) {
    rows.push(HotkeyRow(header = true, text = "#TR_HOTKEY_HEADER_{name}"))
    for (action in actions) {
        rows.push(HotkeyRow(action = action, text = action_text(action)))
    }
}

function action_text(action : HotkeyAction) : string {
    if (action == HotkeyAction.show_advisor_kingdome) {
        return "#TR_HOTKEY_SHOW_ADVISOR_IMPERIAL"
    }
    let name = "{action}"
    return "#TR_HOTKEY_{to_upper(name)}"
}

[window(kind=window)]
struct WindowHotkeyConfig : ModalWindow {
    rows : array<HotkeyRow>
    hotkeys : array<Hotkey>

    function config(var ui : WindowParams) {
        ui {
            pos = (sw(-px(40)) / 2, sh(-px(30)) / 2)
            allow_rmb_goback = true
            default_font = Font.normal_black_on_dark

            Background background_image {
                pack = Pack.unloaded
                id = 9
            }

            OuterPanel background { size = (40, 30) }

            Text title {
                pos = (0, 16)
                size = (px(40), 20)
                align = "center"
                font = Font.large_black_on_light
                text = "#TR_HOTKEY_TITLE"
            }

            Text label_primary {
                pos = (290, 55)
                size = (140, 20)
                align = "center"
                font = Font.normal_black_on_light
                text = "#TR_HOTKEY_LABEL"
            }

            Text label_alt {
                pos = (430, 55)
                size = (140, 20)
                align = "center"
                font = Font.normal_black_on_light
                text = "#TR_HOTKEY_ALTERNATIVE_LABEL"
            }

            InnerPanel content_panel {
                pos = (20, 72)
                size = (35, 22)
            }

            Scrollbar list_scroll {
                pos = (580, 72)
                size = (0, 352)
            }

            Button btn_defaults {
                pos = (240, 430)
                size = (160, 30)
                text = "#TR_BUTTON_RESET_DEFAULTS"
                onclick_event = "reset_defaults"
            }

            Button btn_cancel {
                pos = (410, 430)
                size = (100, 30)
                text = "#TR_BUTTON_CANCEL"
                onclick_event = "go_back"
            }

            Button btn_save {
                pos = (520, 430)
                size = (100, 30)
                text = "#TR_BUTTON_OK"
                onclick_event = "save"
            }

            for (i in range(VISIBLE_ROWS)) {
                let y = 80 + ROW_HEIGHT * i
                Text "trow{i}" { pos = (32, y + 6) }

                Button "kbtn{i}" {
                    pos = (290, y)
                    size = (140, 22)
                    param1 = i
                    param2 = 0
                    onclick_event = "edit_key"
                }

                Button "kbtn{i}alt" {
                    pos = (430, y)
                    size = (140, 22)
                    param1 = i
                    param2 = 1
                    onclick_event = "edit_key"
                }
            }
        }
    }

    function init() {
        log_marker("window_show:window_hotkey_config")
        if (empty(rows)) {
            rows.add_group("ARROWS", ARROWS)
            rows.add_group("GLOBAL", GLOBAL)
            rows.add_group("CITY", CITY)
            rows.add_group("BUILD", BUILD)
            rows.add_group("ADVISORS", ADVISORS)
            rows.add_group("OVERLAYS", OVERLAYS)
            rows.add_group("BOOKMARKS", BOOKMARKS)
            rows.add_group("MILITARY_ORDERS", MILITARY)
            rows.add_group("EDITOR", EDITOR)
        }
        self.load_hotkeys(false)
        w.list_scroll.max_scroll = length(rows) - VISIBLE_ROWS
    }

    function load_hotkeys(defaults : bool) {
        hotkeys.clear()
        for (row in rows) {
            if (!row.header) {
                hotkeys.push(Hotkey(action = row.action, keys = hotkey_keys(row.action, defaults)))
            }
        }
    }

    function hotkey_index(action : HotkeyAction) : int {
        for (hotkey, i in hotkeys, count()) {
            if (hotkey.action == action) {
                return i
            }
        }
        return -1
    }

    function key_text(key, modifiers : int) : string {
        return key != 0 ? hotkey_key_display_name(key, modifiers) : ""
    }

    function draw_background() {
        let scroll = w.list_scroll.scroll
        for (i in range(VISIBLE_ROWS)) {
            let index = i + scroll
            let used = index < length(rows)
            let editable = used && !rows[index].header
            w.element("trow{i}").text = used ? rows[index].text : ""
            w.element("trow{i}").font = editable ? Font.normal_black_on_dark : Font.normal_white_on_dark
            w.element("kbtn{i}").enabled = editable
            w.element("kbtn{i}alt").enabled = editable
            let keys = editable ? hotkeys[self.hotkey_index(rows[index].action)].keys : int4(0)
            w.element("kbtn{i}").text = self.key_text(keys.x, keys.y)
            w.element("kbtn{i}alt").text = self.key_text(keys.z, keys.w)
        }
    }

    function on_edit_key(param1, param2 : int) {
        let index = param1 + w.list_scroll.scroll
        if (index < length(rows) && !rows[index].header) {
            open_window("window_hotkey_editor", int(rows[index].action) * 2 + param2)
        }
    }

    function on_reset_defaults() {
        self.load_hotkeys(true)
    }

    function on_save() {
        for (hotkey in hotkeys) {
            let keys = hotkey.keys
            hotkey_set_mapping(int(hotkey.action), keys.x, keys.y, keys.z, keys.w)
        }
        hotkey_save()
        window_go_back()
    }

    function find_conflict(action : HotkeyAction; alternative : bool; key, modifiers : int) : int {
        for (hotkey, i in hotkeys, count()) {
            let keys = hotkey.keys
            let same = hotkey.action == action
            if (keys.x == key && keys.y == modifiers && !(same && !alternative)) {
                return i
            }
            if (keys.z == key && keys.w == modifiers && !(same && alternative)) {
                return i
            }
        }
        return -1
    }

    function on_event_hotkey_editor_result(action, is_alt, key, modifiers : int) {
        let edited = unsafe(reinterpret<HotkeyAction>(action))
        let conflict = key != 0 ? self.find_conflict(edited, is_alt != 0, key, modifiers) : -1
        if (conflict >= 0) {
            let name = loc(action_text(hotkeys[conflict].action))
            ui_dialog_show_ok(replace(loc("#TR_HOTKEY_DUPLICATE_MESSAGE"), "\{0\}", name),
                loc("#TR_HOTKEY_DUPLICATE_TITLE"))
            return
        }
        let index = self.hotkey_index(edited)
        if (index < 0) {
            return
        }
        if (is_alt != 0) {
            hotkeys[index].keys.z = key
            hotkeys[index].keys.w = modifiers
        } else {
            hotkeys[index].keys.x = key
            hotkeys[index].keys.y = modifiers
        }
    }
}

[window(kind=modal_window)]
struct WindowHotkeyEditor : ModalWindow {
    new_key : int
    new_modifiers : int

    function config(var ui : WindowParams) {
        ui {
            self.place(ui, int2(19, 9))

            OuterPanel background { size = (19, 9) }

            TextCenter title {
                pos = (8, 16)
                size = (px(19) - 16, 24)
                text = "#TR_HOTKEY_EDIT_TITLE"
                font = Font.large_black_on_light
            }

            InnerPanel key_panel {
                pos = (24, 56)
                size = (16, 2)
            }

            TextCenter key_text {
                pos = (24, 65)
                size = (256, 20)
                font = Font.normal_white_on_dark
            }

            Button btn_cancel {
                pos = (24, 100)
                size = (120, 24)
                text = "#TR_BUTTON_CANCEL"
            }

            Button btn_ok {
                pos = (160, 100)
                size = (120, 24)
                text = "#TR_BUTTON_OK"
            }
        }
    }

    function init() {
        new_key = 0
        new_modifiers = 0
    }

    function draw_background() {
        w.key_text.text = hotkey_key_display_name(new_key, new_modifiers)
    }

    function close(accept : bool) {
        window_go_back()
        if (accept) {
            emit(event_hotkey_editor_result(action = w.argument / 2, is_alt = w.argument % 2, key = new_key,
                modifiers = new_modifiers))
        }
    }

    function on_event_hotkey_editor_key(key, modifiers, pressed : int) {
        if (!ui_window_is("window_hotkey_editor")) {
            return
        }
        if (pressed == 0) {
            if (new_key == 0 && key == 0) {
                new_modifiers = modifiers
            }
            return
        }
        if (modifiers == 0 && (key == KEY_ENTER || key == KEY_ESCAPE)) {
            self.close(key == KEY_ENTER)
            return
        }
        if (key != 0) {
            new_key = key
        }
        new_modifiers = modifiers
    }

    function on_btn_cancel() {
        self.close(false)
    }

    function on_btn_ok() {
        self.close(true)
    }
}
