module advisor_ratings_window

require advisor_window

struct RatingColumn {
    name : string
    x : int
    goal : string
    header : int
    best_text : int
}

let RATING_COLUMNS = fixed_array(
    RatingColumn(name = "culture", x = 80, goal = "culture", header = 1, best_text = 65),
    RatingColumn(name = "prosperity", x = 200, goal = "prosperity", header = 2, best_text = 66),
    RatingColumn(name = "monument", x = 320, goal = "monuments", header = 3, best_text = 67),
    RatingColumn(name = "kingdom", x = 440, goal = "kingdom", header = 4, best_text = 68)
)

function monument_rating_reason() : int {
    return (
        army().kingdom_soldiers != 0 ? 8
        : army().enemies != 0 ? 7
        : army().rioters != 0 ? 6
        : ratings().monument < 10 ? 0
        : ratings().monument < 30 ? 1
        : ratings().monument < 60 ? 2
        : ratings().monument < 90 ? 3
        : ratings().monument < 100 ? 4
        : 5
    )
}

function kingdom_rating_reason() : int {
    let above_rank = player_salary_rank() - city_player_rank()
    let salary = above_rank <= 0 ? 0 : city_player_rank() != 0 ? above_rank + 1 : above_rank
    let unpaid_years = finance().tribute_unpaid_years
    let ignored = ratings().ignored_request_penalty
    return (
        salary >= 8 ? 1
        : unpaid_years >= 3 ? 2
        : ignored >= 5 ? 3
        : salary >= 5 ? 4
        : unpaid_years >= 2 ? 5
        : ignored >= 3 ? 6
        : salary >= 3 ? 7
        : finance().tribute_unpaid_last_year ? 8
        : salary >= 2 ? 9
        : ratings().milestone_penalty != 0 ? 10
        : salary != 0 ? 11
        : ratings().kingdom_change == 2 ? 12
        : ratings().kingdom_change == 1 ? 13
        : 0
    )
}

[window(kind=advisor_window)]
struct AdvisorRatingsWindow : AdvisorWindow {
    function config(var ui : WindowParams) {
        ui {
            self.add_advisor(ui, Advisor.ratings, 3, "message_overseer_ratings")

            Image background_image {
                pos = (60, 38)
                pack = Pack.unloaded
                id = 2
            }

            for (column, i in RATING_COLUMNS, count()) {
                Button "rating_{column.name}" {
                    pos = (column.x, 276)
                    size = (120, 60)
                    align = "xcenter"
                    text = loc(53, column.header)
                    tooltip = loc(68, 104 + i)
                    onclick_event = "select_{column.name}"
                    ondraw_event = "draw_{column.name}"
                }
            }

            InnerPanel inner_panel {
                pos = (40, 340)
                size = (35, 5)
            }

            Text advice_header {
                pos = (68, 344)
                font = Font.normal_white_on_dark
            }

            Text advice_text {
                pos = (68, 368)
                wrap = 520
                font = Font.normal_white_on_dark
                multiline = true
            }

            Label header_label {
                pos = (60, 17)
                text = loc(53, 0)
                font = Font.large_black_on_light
            }

            Label population_label {
                pos = (300, 20)
                font = Font.normal_black_on_light
            }

            HelpButton button_help {}
        }
    }

    function init() {
        super.init()
        self.on_select_culture()
        let goal = city().open_play ? 0 : win_goal("population")
        w.population_label.text = goal != 0 ? "{loc(53, 6)}{goal}" : loc(53, 7)
    }

    function value_of(name : string) : int {
        return (
            name == "culture" ? city_rating_culture_now()
            : name == "prosperity" ? ratings().prosperity
            : name == "monument" ? ratings().monument
            : city().kingdom_rating
        )
    }

    function draw_rating(index : int) {
        let column = RATING_COLUMNS[index]
        let pos = w.element("rating_{column.name}").pos
        let value = self.value_of(column.name)
        let goal = city().open_play ? 0 : win_goal(column.goal)
        draw_centered("{value}", pos + int2(0, 22), Font.large_black_on_light, 120)
        draw_centered("{goal} {loc(53, 5)}", pos + int2(0, 42), Font.normal_black_on_light, 120)
        self.draw_column(pos + int2(30, -63), value, goal)
    }

    function draw_column(pos : int2; value, goal : int) {
        let reached = value >= goal
        let shown = reached && value < 25 && game_feature("gameui_complete_ratings_columns") ? 25 : value * 3 / 4
        let base_image = image_id(Pack.general, 189, 0)
        let body = image_id(Pack.general, 189, 1)
        var y = image_size(base_image).y
        ui_draw_image(base_image, pos + int2(-4, y))
        for (_ in 0..2 * shown) {
            y--
            ui_draw_image(body, pos + int2(11, y))
        }
        if (reached) {
            ui_draw_image(image_id(Pack.general, 189, 2), pos + int2(-6, y - 50))
        }
    }

    function on_draw_culture() {
        self.draw_rating(0)
    }

    function on_draw_prosperity() {
        self.draw_rating(1)
    }

    function on_draw_monument() {
        self.draw_rating(2)
    }

    function on_draw_kingdom() {
        self.draw_rating(3)
    }

    function select(index : int; advice : string) {
        let chosen = RATING_COLUMNS[index]
        for (column in RATING_COLUMNS) {
            w.element("rating_{column.name}").selected = column.name == chosen.name
        }
        w.advice_header.text = loc(53, chosen.header)
        w.advice_text.text = self.value_of(chosen.name) > 90 ? loc(53, chosen.best_text) : advice
    }

    function on_select_culture() {
        self.select(0, loc(53, 9 + city_rating_culture_explanation_now()))
    }

    function on_select_prosperity() {
        let trend = loc(53, 20 + ratings().prosperity_trend)
        let reason = ratings().prosperity_reason
        self.select(1, reason != 0 ? "{trend} {loc(53, 20 + reason)}" : trend)
    }

    function on_select_monument() {
        self.select(2, loc(53, 55 + monument_rating_reason()))
    }

    function on_select_kingdom() {
        self.select(3, loc(53, 32 + kingdom_rating_reason()))
    }
}
