module advisor_windows

require engine_natives
require game/script_events

struct AdvisorPage {
    advisor : Advisor
    window : string
}

let ADVISOR_PAGES = fixed_array(
    AdvisorPage(advisor = Advisor.labor, window = "advisor_labors_window"),
    AdvisorPage(advisor = Advisor.military, window = "advisor_military_window"),
    AdvisorPage(advisor = Advisor.fleet, window = "advisor_fleet_window"),
    AdvisorPage(advisor = Advisor.kingdom, window = "advisor_imperial_window"),
    AdvisorPage(advisor = Advisor.ratings, window = "advisor_ratings_window"),
    AdvisorPage(advisor = Advisor.trade, window = "advisor_trade_window"),
    AdvisorPage(advisor = Advisor.population, window = "advisor_population_window"),
    AdvisorPage(advisor = Advisor.health, window = "advisor_health_window"),
    AdvisorPage(advisor = Advisor.education, window = "advisor_education_window"),
    AdvisorPage(advisor = Advisor.entertainment, window = "advisor_entertainment_window"),
    AdvisorPage(advisor = Advisor.religion, window = "advisor_religion_window"),
    AdvisorPage(advisor = Advisor.financial, window = "advisor_financial_window"),
    AdvisorPage(advisor = Advisor.chief, window = "advisor_chief_window"),
    AdvisorPage(advisor = Advisor.monuments, window = "advisor_monuments_window"),
    AdvisorPage(advisor = Advisor.housing, window = "advisor_housing_window")
)

function as_advisor(value : int) : Advisor {
    return unsafe(reinterpret<Advisor>(uint8(value)))
}

function open_window_of(advisor : Advisor) : bool {
    for (entry in ADVISOR_PAGES) {
        if (entry.advisor == advisor) {
            window_show_by_id(entry.window)
            return true
        }
    }
    return false
}

function show_advisors() {
    open_window_of(game_last_advisor())
}

function open_advisor(advisor : Advisor) : bool {
    let available = city_is_advisor_available(advisor)
    if (available == 0 || available == -1) {
        city_show_warning(available == 0 ? "#not_available_in_this_assignment" : "#not_available_yet")
        return false
    }
    game_set_last_advisor(advisor)
    return open_window_of(advisor)
}

function first_available_advisor() : Advisor {
    for (id in range(1, int(Advisor.max))) {
        if (city_is_advisor_available(as_advisor(id)) != 0) {
            return as_advisor(id)
        }
    }
    return Advisor.none
}

function show_available_advisor() {
    if (city_is_advisor_available(game_last_advisor()) == 0) {
        let advisor = first_available_advisor()
        if (advisor == Advisor.none) {
            city_show_warning("#not_available_in_this_assignment")
            return
        }
        game_set_last_advisor(advisor)
    }
    show_advisors()
}

[script_call]
function open_advisor_window(advisor : int) : bool {
    return open_advisor(as_advisor(advisor))
}

[on_event]
function on_show_advisor(ev : event_show_advisor) {
    let advisor = as_advisor(ev.advisor)
    if (game_last_advisor() == advisor && !ui_window_is("window_city")) {
        ui_window_city_show()
    } else {
        open_advisor(advisor)
    }
}
