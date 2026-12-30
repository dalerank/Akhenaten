require tests/integral_test

let MAP = "_editor_rt.map"
let MAP_FILE = "Maps/_editor_rt.map"

[export]
function run_test() {
    check(game_init_editor(), "the editor opens")
    check(akhenaten::editor_is_active(), "the editor is active")
    let window = game_window_get_id()
    check(window == "window_editor_map" || window == "window_editor_top_menu", "the window of the editor, got {window}")
    check(game_editor_write_scenario(MAP_FILE), "the map is written")
    check(game_file_exists(MAP_FILE), "the written map is on the disk")
    check(game_editor_load_scenario(MAP_FILE), "the map is loaded")
    check(akhenaten::editor_is_active(), "the editor is active after the load")
    game_delete_map(MAP)
}
