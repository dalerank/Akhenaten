module festivals

require engine_natives
require game/script_events
require ../figures/festival_priest_walker.das

struct FestivalRule {
    size : FestivalType
    people_per_deben : int
    base_cost : int
    base_months : int
    people_per_month : int
    happiness : int3
    message : string
}

let FESTIVAL_RULES = fixed_array(
    FestivalRule(size = FestivalType.small, people_per_deben = 20, base_cost = 10, base_months = 2,
        people_per_month = 1000, happiness = int3(7, 2, 1), message = "message_common_festival"),
    FestivalRule(size = FestivalType.large, people_per_deben = 10, base_cost = 20, base_months = 3,
        people_per_month = 1500, happiness = int3(9, 3, 2), message = "message_lavish_festival"),
    FestivalRule(size = FestivalType.grand, people_per_deben = 5, base_cost = 40, base_months = 4,
        people_per_month = 2000, happiness = int3(12, 5, 3), message = "message_grand_festival")
)
let PEOPLE_PER_BEER = 50
let EFFECT_MONTHS = 12
let THEME_MONTHS = 2
let REMEMBERED_MONTHS = 60
let CELEBRANTS_PER_SIZE = 10

function festival_cost(size : FestivalType) : int {
    for (rule in FESTIVAL_RULES) {
        if (rule.size == size) {
            return population().current / rule.people_per_deben + rule.base_cost
        }
    }
    return 0
}

function festival_months(size : FestivalType) : int {
    for (rule in FESTIVAL_RULES) {
        if (rule.size == size) {
            return population().current / rule.people_per_month + rule.base_months
        }
    }
    return 0
}

function festival_beer() : int {
    return population().current / PEOPLE_PER_BEER + 1
}

function short_of_beer() : bool {
    return yards_stored(Resource.beer) < festival_beer()
}

function drop_grand_without_beer() {
    if (festival().chosen_size == int(FestivalType.grand) && short_of_beer()) {
        festival().chosen_size = int(FestivalType.large)
    }
}

function choose_festival(size : FestivalType) {
    drop_grand_without_beer()
    if (size != FestivalType.grand || !short_of_beer()) {
        festival().chosen_size = int(size)
    }
}

[on_event]
function on_schedule_festival(ev : event_player_schedule_festival) {
    drop_grand_without_beer()
    let size = unsafe(reinterpret<FestivalType>(uint8(ev.size)))
    festival().planned_god = int(ev.god)
    festival().planned_size = ev.size
    festival().months_till_next = festival_months(size)
    plan_cult_festival(ev.theme, ev.cult)
    emit(event_finance_request(kind = FinanceRequestType.requests_and_festivals, deben = festival_cost(size)))
    emit(event_festival_hold(god = ev.god, kind = size))
    if (size == FestivalType.grand) {
        emit(event_storageyards_remove_resource(resource = Resource.beer, amount = festival_beer()))
    }
}

function festival_effect_turn() : int {
    if (festival().first_festival_effect_months <= 0) {
        festival().first_festival_effect_months = EFFECT_MONTHS
        return 0
    }
    if (festival().second_festival_effect_months <= 0) {
        festival().second_festival_effect_months = EFFECT_MONTHS
        return 1
    }
    return 2
}

function honour_cult(cult, theme : int) : bool {
    if (!game_feature("gameplay_enhanced_local_cults")) {
        return false
    }
    city_local_cults_refresh()
    if (!city_local_cults_is_active(cult)) {
        return false
    }
    city_local_cults_apply_cult_festival(cult, theme)
    return true
}

function honour_god(god, theme : int) {
    if (god >= MAX_GODS) {
        return
    }
    god_festival_held(god)
    if (game_feature("gameplay_enhanced_festival_calendar") || game_feature("gameplay_enhanced_local_cults")) {
        city_local_cults_apply_theme(theme, THEME_MONTHS)
    }
    if (festival().planned_size == int(FestivalType.grand) && game_feature("gameplay_change_grandfestival")) {
        god_may_bless_again(god)
    }
}

[script_call]
function hold_festival() {
    if (!festival_square_built()) {
        return
    }
    let turn = festival_effect_turn()
    festival().months_since_festival = 1
    if (!honour_cult(planned_cult(), planned_cult_theme())) {
        honour_god(festival().planned_god, planned_cult_theme())
    }
    for (rule in FESTIVAL_RULES) {
        if (int(rule.size) == festival().planned_size) {
            houses_change_happiness(rule.happiness[turn])
            popup_message(rule.message)
        }
    }
    spawn_festival_priests(festival().planned_size * CELEBRANTS_PER_SIZE)

    festival().planned_size = int(FestivalType.none)
    festival().months_till_next = 0
    plan_cult_festival(0, 0)
}

[script_call]
function festival_month() {
    festival().months_since_festival = min(festival().months_since_festival + 1, REMEMBERED_MONTHS)
    festival().first_festival_effect_months = max(festival().first_festival_effect_months - 1, 0)
    festival().second_festival_effect_months = max(festival().second_festival_effect_months - 1, 0)
    if (festival().planned_size == int(FestivalType.none)) {
        return
    }
    festival().months_till_next = max(festival().months_till_next - 1, 0)
    if (festival().months_till_next == 0) {
        hold_festival()
    }
}
