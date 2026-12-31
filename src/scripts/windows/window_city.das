module window_city

require window_base
require top_menu
require game/city/victory
require game/city/bookmarks

let QUICKSAVE_FILE = "quicksave.svx"
let PAUSE_PANEL = int2(28, 3)
let TIME_TEXTS = 6

[window(kind=hud, name=window_city)]
struct WindowCity : WindowBase {
    function config(var ui : WindowParams) {
        ui {
            Dummy background {}
        }
    }

    function on_draw_top_bar() {
        var menu = top_menu()
        if (menu != null) {
            menu.draw_bar()
        }
    }

    function on_draw_foreground() {
        var menu = top_menu()
        if (menu != null) {
            menu.draw_over_bar()
        }
    }

    function on_draw_top_menu() {
        draw_top_menu()
    }

    function on_handle_top_menu() {
        var menu = top_menu()
        if (menu == null || !menu.handle_bar()) {
            ui_widget_sidebar_city_handle_mouse()
        }
    }

    function on_draw_panels() {
        self.draw_paused()
        self.draw_time_left()
    }

    function draw_time_left() {
        let limit = win_criteria().time_limit.enabled
        if (mission().has_won != 0 || !(limit || win_criteria().survival_time.enabled)) {
            return
        }
        let font = int(Font.normal_black_on_light)
        let text = loc(TIME_TEXTS, limit ? 2 : 3)
        let months = 12 - city().month + 12 * max(city_end_year() - city().year - 1, 0)
        ui_panel(int2(1, 25), int2(15, 1), UI_PANEL_SMALL)
        ui_text_abs(text, int2(6, 29), font)
        ui_text_abs("@{months} ", int2(6 + ui_text_width(text, font), 29), font)
    }

    function draw_paused() {
        if (!game_paused()) {
            return
        }
        let width = px(PAUSE_PANEL.x)
        let view = camera_view_rect()
        let x = view.x + (view.z - width) / 2
        let text = replace(loc("#TR_GAME_PAUSED"), "\{0\}", hotkey_name(HotkeyAction.toggle_pause))
        ui_panel(int2(x, 40), PAUSE_PANEL, UI_PANEL_OUTER)
        ui_draw_label_ex(text, int2(x, 58), int(Font.normal_black_on_light), UI_ALIGN_CENTERED, width)
    }

    function on_event_save_city() {
        if (ui_window_is("window_city") && saves_allowed("save")) {
            window_show_by_id("file_dialog_save")
        }
    }

    function on_event_load_city() {
        if (ui_window_is("window_city") && saves_allowed("load")) {
            window_show_by_id("file_dialog_load")
        }
    }

    function on_event_quicksave() {
        if (ui_window_is("window_city") && saves_allowed("save")) {
            city_show_warning(game_write_savegame(QUICKSAVE_FILE) ? "#quicksave_ok" : "#quicksave_failed")
        }
    }

    function on_event_quickload() {
        if (!ui_window_is("window_city") || !saves_allowed("load")) {
            return
        }
        if (!game_file_exists("Save/{game_option_text("gameopt_player_name")}/{QUICKSAVE_FILE}")) {
            city_show_warning("#quicksave_missing")
            return
        }
        city_show_warning(game_load_savegame(QUICKSAVE_FILE) ? "#quickload_ok" : "#quickload_failed")
    }

    function on_event_set_bookmark(value : int) {
        set_bookmark(value, camera_view_center())
    }

    function on_event_goto_bookmark(value : int) {
        let tile = bookmarked_tile(value)
        if (tile.x >= 0 && tile.y >= 0) {
            camera_go_to_bookmark_tile(tile)
        }
    }

    function on_event_copy_build_from_cursor() {
        let kind = building_under(screen_city_current_tile())
        if (kind != BuildingType.none) {
            emit(event_city_building_mode(value = int(kind)))
        }
    }
}

function saves_allowed(action : string) : bool {
    if (game_feature.gameopt_ironwill) {
        city_show_warning("#ironwill_{action}_blocked")
        return false
    }
    return true
}

function hotkey_name(action : HotkeyAction) : string {
    let keys = hotkey_keys(action, false)
    return (
        keys.x != 0 ? string(hotkey_key_display_name(keys.x, keys.y))
        : keys.z != 0 ? string(hotkey_key_display_name(keys.z, keys.w))
        : ""
    )
}

function building_under(tile : int2) : BuildingType {
    if (tile.x < 0 || tile.y < 0) {
        return BuildingType.none
    }
    let id = building_at(tile.x, tile.y)
    if (id != 0 && get_building(id).building_type != BuildingType.none
        && get_building(id).state != BuildingState.unused) {
        let main & = get_building(building_main_id(id))
        return main.is_house ? BuildingType.house_crude_hut : main.building_type
    }
    return (
        map_terrain_is(tile, TERRAIN_GATEHOUSE) ? BuildingType.decorative_gatehouse
        : map_terrain_is(tile, TERRAIN_WALL) ? unsafe(reinterpret<BuildingType>(map_wall_building_type(tile)))
        : map_terrain_is(tile, TERRAIN_ROAD) ? (map_property_is_plaza_or_earthquake(tile) ? BuildingType.plaza
            : BuildingType.road)
        : map_terrain_is(tile, TERRAIN_GARDEN) ? BuildingType.gardens
        : map_terrain_is(tile, TERRAIN_CANAL) ? BuildingType.irrigation_ditch
        : BuildingType.none
    )
}
