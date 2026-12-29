require tests/integral_test
require strings

// The info lines of the population advisor end with "..." when they are wider than the row. A click on such a line
// opens a popup with the full text, a line that fits opens nothing.

let WIDTH = 512
let WINDOW = "advisor_population_window"
let POPUP = "window_popup_dialog_ok"
let SHORT_LINE = "A jelenlegi lakóhelyek befogadóképessége: 12"
let LONG_LINE = "Összességében emberek érkeznek, vagy szeretnének érkezni a városunkba. Az alacsony bérek csökkentik a városunkba érkező bevándorlást."

function popup_opens(row : int) : bool {
    send_window_event(WINDOW, "info_line_click", row)
    if (!ui_window_is(POPUP)) {
        return false
    }
    check(length(test_window_ui_text(POPUP, "text")) > 3, "the popup of the line {row} has the text")
    window_go_back()
    test_pump_frames(3)
    return true
}

[export]
function run_test() {
    let font = int(Font.normal_white_on_dark)
    check_equal(ui_text_ellipsize(SHORT_LINE, font, WIDTH), SHORT_LINE, "a short line")
    let cut = ui_text_ellipsize(LONG_LINE, font, WIDTH)
    check_not_equal(cut, LONG_LINE, "a long line")
    check(ends_with(cut, "..."), "a long line ends with dots: {cut}")
    check(ui_text_width(cut, font) < ui_text_width(LONG_LINE, font), "the cut line is narrower")

    test_ensure_city_session()
    game_language_set_current("hu")
    test_pump_frames(5)
    show_advisor(Advisor.population)
    check(ui_window_is(WINDOW), "the population advisor is open")

    var popups = 0
    for (row in range(4)) {
        popups += popup_opens(row) ? 1 : 0
        check(ui_window_is(WINDOW), "the advisor is open again after the line {row}")
    }
    check(popups > 0, "a cut line opens a popup")
    check(popups < 4, "a line that fits opens no popup")

    game_language_set_current("en")
    ui_window_city_show()
    test_pump_frames(5)
}
