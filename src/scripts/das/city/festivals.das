module festivals

require engine_natives
require game/script_events

struct FestivalRule {
    size : FestivalType
    people_per_deben : int
    base_cost : int
    base_months : int
    people_per_month : int
}

let FESTIVAL_RULES = fixed_array(
    FestivalRule(size = FestivalType.small, people_per_deben = 20, base_cost = 10, base_months = 2,
        people_per_month = 1000),
    FestivalRule(size = FestivalType.large, people_per_deben = 10, base_cost = 20, base_months = 3,
        people_per_month = 1500),
    FestivalRule(size = FestivalType.grand, people_per_deben = 5, base_cost = 40, base_months = 4,
        people_per_month = 2000)
)
let PEOPLE_PER_BEER = 50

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
