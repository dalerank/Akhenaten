require tests/integral_test

let MAP = "map"
let BUILD_MENU = "build_menu"
let WINDOWS = fixed_array(MAP, "attributes", "allowed_buildings", BUILD_MENU, "demand_changes",
    "edit_demand_change", "edit_invasion", "edit_price_change", "edit_request", "empire", "invasions",
    "price_changes", "requests", "special_events", "start_year", "starting_conditions", "win_criteria")
let BUILD_MENU_TABS = fixed_array(3, 6)

enum EditorTool {
    grass = 0
    access_ramp = 9
    road = 10
    entry_point = 15
    native_hut = 21
}

let TOOLS = fixed_array(EditorTool.grass, EditorTool.road, EditorTool.entry_point, EditorTool.native_hut,
    EditorTool.access_ramp)

function check_frame(what : string) {
    test_pump_frames(3)
    check_equal(test_render_window_immediate_draws(), 0, "the calls of the renderer while {what} is drawn")
}

function check_window(name : string; tab : int = 0) {
    check(test_editor_show_window(name, tab), "the window {name} opens")
    check_frame("{name}, {tab},")
}

[export]
function run_test() {
    check(game_init_editor(), "the editor opens")
    test_editor_fill_events()
    for (name in WINDOWS) {
        check_window(name)
    }
    for (tab in BUILD_MENU_TABS) {
        check_window(BUILD_MENU, tab)
    }

    test_editor_show_window(MAP, 0)
    test_mouse_move(300, 300)
    for (tool, i in TOOLS, count()) {
        test_editor_set_tool(int(tool))
        test_mouse_move(300 + i, 300)
        check_frame("the tool {tool}")
    }
}
