module ai_governor_window

require modal_window

let JOBS = fixed_array(
    "active", "clear_ruins", "cover_fire", "cover_collapse", "build_housing", "serve_water", "serve_food",
    "serve_religion", "serve_health", "serve_entertainment", "collect_taxes", "defend_city", "hold_funds",
    "manage_trade", "open_routes", "mine_gold", "catch_fish"
)
let LEFT_COLUMN = 9
let AMOUNT_STEP = 100

struct GovernorAmount {
    id : string
    option : string
    text : string
}

let AMOUNTS = fixed_array(
    GovernorAmount(id = "target", option = "target_population", text = "#ai_governor_target_population"),
    GovernorAmount(id = "funds", option = "min_funds", text = "#ai_governor_min_funds"),
    GovernorAmount(id = "target_funds", option = "target_funds", text = "#ai_governor_target_funds")
)

[window(kind=modal_window)]
struct AiGovernorWindow : ModalWindow {
    function config(var ui : WindowParams) {
        ui {
            self.add_frame(ui, int2(40, 28), "#ai_governor_title")
            let plain = Font.normal_black_on_light

            for (job, i in JOBS, count()) {
                let pos = int2(i < LEFT_COLUMN ? 24 : 330, 52 + 28 * (i % LEFT_COLUMN))

                Checkbox "{job}" {
                    pos = pos
                    param1 = i
                    checkedfn = "job_enabled"
                    onclick_event = "toggle"
                }

                Text "{job}_label" {
                    pos = pos + int2(32, 5)
                    text = "#ai_governor_{job}"
                    font = plain
                }
            }

            for (amount, i in AMOUNTS, count()) {
                let y = 310 + 30 * i

                Text "{amount.id}_label" {
                    pos = (24, y)
                    text = amount.text
                    font = plain
                }

                Text "{amount.id}_value" {
                    pos = (250, y)
                    font = plain
                }

                ArrowDown "{amount.id}_down" {
                    pos = (330, y - 6)
                    param1 = i
                    param2 = -AMOUNT_STEP
                    onclick_event = "change"
                }

                ArrowUp "{amount.id}_up" {
                    pos = (354, y - 6)
                    param1 = i
                    param2 = AMOUNT_STEP
                    onclick_event = "change"
                }
            }

            OkButton btnok {
                margin = Margin(centerx = -20, bottom = -40)
                onclick_event = "go_back"
            }
        }
    }

    function draw_background() {
        for (amount in AMOUNTS) {
            w.element("{amount.id}_value").text = "{governor_option(amount.option)}"
        }
    }

    function job_enabled(param1 : int) : bool {
        return governor_option(JOBS[param1]) != 0
    }

    function on_toggle(param1 : int) {
        set_governor_option(JOBS[param1], governor_option(JOBS[param1]) == 0 ? 1 : 0)
    }

    function on_change(param1, param2 : int) {
        let option = AMOUNTS[param1].option
        set_governor_option(option, max(0, governor_option(option) + param2))
    }
}
