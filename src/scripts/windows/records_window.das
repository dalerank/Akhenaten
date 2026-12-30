module records_window

require window_base

let RECORD_ROWS = 10

[window(kind=window)]
struct RecordsWindow : WindowBase {
    function config(var ui : WindowParams) {
        ui {
            pos = (sw(-px(40)) / 2, sh(-px(30)) / 2)
            allow_rmb_goback = true

            Background background_image {
                pack = Pack.unloaded
                id = 9
            }

            OuterPanel background { size = (40, 30) }

            Header title {
                margin = Margin(top = 20)
                size = (px(40), 20)
                text = loc(296, 0)
                align = "center"
            }

            for (i in range(RECORD_ROWS)) {
                Text "record_{i}" {
                    pos = (16, 70 + 16 * i)
                    size = (px(33), 16)
                    font = Font.normal_black_on_light
                }
            }

            Text bottom_text {
                margin = Margin(bottom = -35)
                size = (px(40), 20)
                text = loc(31, 1)
                font = Font.normal_black_on_light
                align = "center"
            }
        }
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
