module records_window

require window_base

let RECORD_ROWS = 10

[window(kind=window)]
struct RecordsWindow : WindowBase {
    function config(var p : WindowParams) {
        p.pos = int2(sw(-px(40)) / 2, sh(-px(30)) / 2)
        p.allow_rmb_goback = true
        p.add("background_image", Background(pack = Pack.unloaded, id = 9))
        p.add("background", OuterPanel(size = int2(40, 30)))
        p.add("title", Header(text = loc(296, 0), size = int2(px(40), 20), align = "center", margin = Margin(top = 20)))
        for (i in range(RECORD_ROWS)) {
            p.add("record_{i}", Text(pos = int2(16, 70 + 16 * i), size = int2(px(33), 16),
                font = Font.normal_black_on_light))
        }
        p.add("bottom_text", Text(text = loc(31, 1), font = Font.normal_black_on_light, size = int2(px(40), 20),
            align = "center", margin = Margin(bottom = -35)))
    }

    function init() {
        log_marker("window_show:records_window")
        highscores_load()
        let count = highscores_count()
        for (i in range(RECORD_ROWS)) {
            let played = i < count && highscore_nonempty(i)
            w.element("record_{i}").text = played ? self.record_text(i) : "#records_not_played_yet"
        }
    }

    function record_text(i : int) : string {
        let ratings = "C:{highscore_culture(i)} P:{highscore_prosperity(i)} K:{highscore_kingdom(i)}"
        let city = "m:{highscore_months(i)} F:{highscore_funds(i)} Pop:{highscore_population(i)}"
        return "{i + 1}. M:{highscore_mission(i)}  S:{highscore_score(i)}  {ratings}  {city}"
    }
}
