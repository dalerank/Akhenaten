module build_menu_window

require drop_menu
require top_menu
require game/city/build_menu

let ROW_WIDTH = 384
let ROW_HEIGHT = 20
let ROW_STEP = 24
let ROWS_BOTTOM = 432
let ROWS_TOP = 30
let ROWS_RIGHT = 394
let TEXT_OFFSET = int2(8, 3)
let COST_RIGHT = 102
let LABEL_WIDTH = 274

[window(kind=modal_window, name=build_menu_widget)]
struct BuildMenuWindow : WindowBase {
    function config(var ui : WindowParams) {
        ui {
            allow_rmb_goback = true
            sim_time_runs = true

            Dummy background { size = (155, 200) }
        }
    }

    function init() {
        enter_build_menu(build_menu().requested)
    }

    function on_go_back() {
        leave_build_menu()
    }

    function handle_input() {
        ui_widget_sidebar_city_handle_mouse_build_menu()
    }

    function draw_background() {
        ui_window_city_draw_panels()
        draw_top_menu()
    }

    function draw() {
        ui_window_city_draw()
        ui_widget_sidebar_city_draw_foreground()

        let menu = build_menu().opened
        let top = max(ROWS_BOTTOM - ROW_STEP * (build_menu_count(menu) - 1), ROWS_TOP)
        var row = 0
        for (item in build_menu_items(menu)) {
            if (!build_menu_offers(item)) {
                continue
            }
            if (!build_menu().hidden[int(item)]) {
                self.draw_item(item, top + ROW_STEP * row)
            }
            row++
        }
    }

    function draw_item(item : BuildingType; y : int) {
        let right = ui_widget_sidebar_city_offset_x()
        let pos = int2(right - ROWS_RIGHT, y)
        let size = int2(ROW_WIDTH, ROW_HEIGHT)
        let built = unique_building_built(item)
        if (ui_button_clicked("", pos, size, Font.normal_black_on_light,
            UI_PANEL_SMALL | (built ? UI_DARKENED : 0), "")) {
            choose_menu_item(item)
        }
        let font = built || mouse_in(pos, size) ? Font.normal_black_on_dark : Font.normal_black_on_light
        ui_draw_label_ex(item_text(item), pos + TEXT_OFFSET, int(font), 0, LABEL_WIDTH)
        let cost = is_build_menu(item) ? 0 : building_params(item).price
        if (cost > 0) {
            ui_text_abs("{cost} {loc("#top_menu_funds")}", int2(right - COST_RIGHT, y + TEXT_OFFSET.y), int(font))
        }
    }
}

function item_text(item : BuildingType) : string {
    for (field in fixed_array("build_menu_text", "info_title_id")) {
        let text = building_static_text(int(item), field)
        if (!empty(text)) {
            return text
        }
    }
    return loc(28, int(item))
}
