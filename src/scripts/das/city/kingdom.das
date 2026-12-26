module kingdom

require engine_natives
require game/script_events

struct GiftRule {
    rate : int
    minimum : int
}

let GIFT_RULES = fixed_array(
    GiftRule(rate = 8, minimum = 20),
    GiftRule(rate = 4, minimum = 50),
    GiftRule(rate = 2, minimum = 100)
)
let GIFT_SIZES = 3
let GIFT_ITEMS = 4
let REWARDED_GIFTS = 4

function set_gift_costs(savings : int) {
    for (rule, size in GIFT_RULES, 0..GIFT_SIZES) {
        gift(kingdom(), size).cost = max(savings, 0) / rule.rate + rule.minimum
    }
}

function can_send_gift(size : int) : bool {
    return gift(kingdom(), size).cost <= kingdom().personal_savings
}

function change_rating(delta : int) {
    kingdom().rating = clamp(kingdom().rating + delta, 0, kingdom().rating_cap)
}

[on_event]
function on_gifts_update(ev : event_kingdome_update_gifts) {
    set_gift_costs(ev.personal_savings)
}

[on_event]
function on_mission_start(ev : event_mission_start) {
    for (size in 0..GIFT_SIZES) {
        gift(kingdom(), size).item = 0
    }
    set_gift_costs(kingdom().personal_savings)
}

[on_event]
function on_send_gift(ev : event_send_gift_to_kingdome) {
    let size = ev.gift_size
    if (size < 0 || size >= GIFT_SIZES || !can_send_gift(size)) {
        return
    }
    let sent = max(kingdom().gift_overdose_penalty, 0)
    if (sent < REWARDED_GIFTS) {
        kingdom().gift_overdose_penalty = sent + 1
        change_rating(gift_rating_change(sent, size))
    }
    kingdom().months_since_gift = 0
    var present & = unsafe(gift(kingdom(), size))
    present.item = (present.item + 1) % GIFT_ITEMS
    kingdom().personal_savings -= present.cost
}

[on_event]
function on_set_salary(ev : event_player_set_salary) {
    kingdom().salary_rank = ev.rank
    kingdom().salary_amount = rank_salary(ev.rank)
}

[on_event]
function on_set_donation(ev : event_player_set_donation_amount) {
    kingdom().donate_amount = max(0, min(ev.amount, kingdom().personal_savings))
}

[on_event]
function on_donate(ev : event_player_donate_to_city) {
    emit(event_finance_donation(amount = ev.amount))
    kingdom().personal_savings -= ev.amount
    city_finance_calculate_totals()
}
