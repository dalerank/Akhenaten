log_info("akhenaten: ui advisors window started")

function advisor_autoconfig_section(advisor) {
    switch (advisor) {
        case ADVISOR_LABOR: return "advisor_labors_window"
        case ADVISOR_MILITARY: return "advisor_military_window"
        case ADVISOR_FLEET: return "advisor_fleet_window"
        case ADVISOR_KINGDOM: return "advisor_imperial_window"
        case ADVISOR_RATINGS: return "advisor_ratings_window"
        case ADVISOR_TRADE: return "advisor_trade_window"
        case ADVISOR_POPULATION: return "advisor_population_window"
        case ADVISOR_HEALTH: return "advisor_health_window"
        case ADVISOR_EDUCATION: return "advisor_education_window"
        case ADVISOR_ENTERTAINMENT: return "advisor_entertainment_window"
        case ADVISOR_RELIGION: return "advisor_religion_window"
        case ADVISOR_FINANCIAL: return "advisor_financial_window"
        case ADVISOR_CHIEF: return "advisor_chief_window"
        case ADVISOR_MONUMENTS: return "advisor_monuments_window"
        case ADVISOR_HOUSING: return "advisor_housing_window"
        default: return null
    }
}

function window_advisors_show() {
    var section = advisor_autoconfig_section(game.last_advisor)
    if (!section) {
        return
    }
    window_show_by_id(section)
}

function window_advisors_show_advisor(advisor) {
    var avail = city.is_advisor_available(advisor)
    if (avail === 0 || avail === -1) {
        city.warnings.show(avail === 0 ? "#not_available_in_this_assignment" : "#not_available_yet")
        return 0
    }
    game.last_advisor = advisor
    var section = advisor_autoconfig_section(advisor)
    if (!section) {
        return 0
    }
    window_show_by_id(section)
    return 1
}

function window_advisors_show_checked() {
    var avail = 0
    var last = game.last_advisor
    if (city.is_advisor_available(last)) {
        avail = 1
    } else {
        for (var adv = ADVISOR_NONE + 1; adv < ADVISOR_MAX; adv++) {
            if (city.is_advisor_available(adv)) {
                game.last_advisor = adv
                avail = 1
                break
            }
        }
    }
    if (avail === 1) {
        window_advisors_show()
    } else {
        var text = (avail === 0) ? "#not_available_in_this_assignment" : "#not_available_yet"
        city.warnings.show(text)
    }
}

[es=event_show_advisor]
function on_event_show_advisor_hotkey(ev) {
    if (ui.window_is("window_city")) {
        window_advisors_show_advisor(ev.advisor)
        return
    }

    if (game.last_advisor === ev.advisor) {
        ui.window_city_show()
    } else {
        window_advisors_show_advisor(ev.advisor)
    }
}
