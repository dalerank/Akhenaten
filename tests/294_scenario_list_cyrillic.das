require tests/integral_test
require strings

let WINDOW = "window_scenario_selection"
let MISSIONS = "scenario_map_list"

function is_cyrillic(text : string) : bool {
    for (i in range(length(text))) {
        let byte = character_at(text, i)
        if (byte >= 0xD0 && byte <= 0xD3) {
            return true
        }
    }
    return false
}

[export]
function run_test() {
    let language = game_language_current()
    check(game_language_set_current("ru"), "the game is in Russian")
    send_window_event("window_main_menu", "free_play")
    test_pump_frames(2)
    test_draw_frames(2)

    var row = 0
    var cyrillic = 0
    for (id in range(100)) {
        if (akhenaten::mission_exists(id)) {
            let drawn = test_window_list_draw_text(WINDOW, MISSIONS, row)
            check_equal(drawn, mission_title(id), "the row {row}")
            cyrillic += is_cyrillic(drawn) ? 1 : 0
            row++
        }
    }
    check(row > 0, "there are missions of free play")
    check(cyrillic > 0, "the list has Cyrillic titles")
    game_language_set_current(language != "" ? language : "en")
}
