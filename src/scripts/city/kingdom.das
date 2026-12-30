module kingdom

require engine_natives
require game/script_events

struct GiftRule {
    rate : int
    minimum : int
    rating_by_sent : int4
}

let GIFT_RULES = fixed_array(
    GiftRule(rate = 8, minimum = 20, rating_by_sent = int4(3, 1, 0, 0)),
    GiftRule(rate = 4, minimum = 50, rating_by_sent = int4(5, 3, 1, 0)),
    GiftRule(rate = 2, minimum = 100, rating_by_sent = int4(10, 5, 3, 1))
)
let GIFT_SIZES = 3
let GIFT_ITEMS = 4
let REWARDED_GIFTS = 4
let GIFT_MEMORY_MONTHS = 12

let RANK_SALARIES = fixed_array(0, 2, 5, 8, 12, 20, 30, 40, 60, 80, 100)
let PHARAOH_RANK = 10

let DEBT_PENALTY_YEARS = 10

struct DebtPenalty {
    difficulty : string
    by_year : int[DEBT_PENALTY_YEARS]
}

let DEBT_PENALTIES = fixed_array(
    DebtPenalty(difficulty = "very easy", by_year = fixed_array(-2, -5, -7, -10, -15, -20, -27, -35, -47, -50)),
    DebtPenalty(difficulty = "easy", by_year = fixed_array(-3, -7, -12, -20, -30, -35, -40, -45, -50, -50)),
    DebtPenalty(difficulty = "normal", by_year = fixed_array(-5, -10, -20, -35, -50, -50, -50, -50, -50, -50)),
    DebtPenalty(difficulty = "hard", by_year = fixed_array(-10, -25, -40, -50, -50, -50, -50, -50, -50, -50)),
    DebtPenalty(difficulty = "very hard", by_year = fixed_array(-15, -35, -50, -50, -50, -50, -50, -50, -50, -50))
)

let OPEN_PLAY_RATING = 50
let YEARLY_DECAY = -1
let DECAY_FROM_MISSION = 2
let PROFIT_BONUS = 1
let UNPAID_TRIBUTE_CHANGE = fixed_array(-3, -3, -5, -8, -8)
let MODEST_SALARY_BONUS = 1
let MILESTONE_BONUS = 5
let MILESTONE_PENALTY = 2
let RA_COMPLEX_BONUS = 1

enum RatingChange {
    dropping
    stalling
    rising
}

function set_gift_costs(savings : int) {
    for (rule, size in GIFT_RULES, 0..GIFT_SIZES) {
        gift(kingdom(), size).cost = max(savings, 0) / rule.rate + rule.minimum
    }
}

function can_send_gift(size : int) : bool {
    return gift(kingdom(), size).cost <= kingdom().personal_savings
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
        kingdom().change_rating(GIFT_RULES[size].rating_by_sent[sent])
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

[script_call]
function rank_salary(rank : int) : int {
    return rank >= 0 && rank < length(RANK_SALARIES) ? RANK_SALARIES[rank] : 0
}

function clear_debt() {
    kingdom().months_in_debt = 0
    kingdom().years_in_debt = 0
}

[script_call]
function kingdom_rescue_loan() {
    if (city_finance_treasury() >= 0) {
        clear_debt()
        kingdom().bailout_refused_message_shown = 0
        return
    }
    if (kingdom().bailout_taken != 0) {
        if (kingdom().bailout_refused_message_shown == 0) {
            kingdom().bailout_refused_message_shown = 1
            popup_message("message_debt_again")
        }
        return
    }
    let loan = mission().rescue_loan
    emit(event_finance_donation(amount = loan))
    city_finance_calculate_totals()
    kingdom().bailout_taken = 1
    if (loan <= 0) {
        return
    }
    if (kingdom().player_rank == PHARAOH_RANK) {
        popup_message("message_out_of_money_again")
    } else {
        popup_message("message_out_of_money")
        reduce_prosperity_after_bailout()
    }
}

[script_call]
function kingdom_debt_month() {
    if (city_finance_treasury() >= 0) {
        clear_debt()
        return
    }
    kingdom().months_in_debt++
    if (kingdom().months_in_debt == 0 || kingdom().months_in_debt % 12 != 0) {
        return
    }
    let years = kingdom().years_in_debt + 1
    kingdom().years_in_debt = years
    kingdom().change_rating(DEBT_PENALTIES[game_difficulty()].by_year[clamp(years, 1, DEBT_PENALTY_YEARS) - 1])
    popup_message("message_debt_anniversary")
}

[script_call]
function kingdom_month() {
    if (city().open_play) {
        kingdom().rating = OPEN_PLAY_RATING
        return
    }
    kingdom().months_since_gift++
    if (kingdom().months_since_gift >= GIFT_MEMORY_MONTHS) {
        kingdom().gift_overdose_penalty = 0
    }
    kingdom().change_rating(0)
}

function yearly_decay() : int {
    if (game_feature("gameplay_save_year_kingdome_rating")) {
        return 0
    }
    return mission().mode != ScenarioMode.normal || mission().id >= DECAY_FROM_MISSION ? YEARLY_DECAY : 0
}

function finance_change() : int {
    if (finance().tribute_unpaid_last_year) {
        let years = clamp(finance().tribute_unpaid_years, 0, length(UNPAID_TRIBUTE_CHANGE) - 1)
        return UNPAID_TRIBUTE_CHANGE[years]
    }
    return finance_last_year().expenses.total < finance_last_year().income.total ? PROFIT_BONUS : 0
}

function salary_change() : int {
    let ranked = kingdom().player_rank != 0
    let ranks_above = kingdom().salary_rank - kingdom().player_rank
    if (ranks_above > 0) {
        kingdom().kingdom_salary_penalty = ranks_above + (ranked ? 1 : 0)
        return -ranks_above
    }
    return ranked && ranks_above < 0 ? MODEST_SALARY_BONUS : 0
}

function milestone_percent() : int {
    let win & = unsafe(win_criteria())
    let years = fixed_array(win.milestone25_year, win.milestone50_year, win.milestone75_year)
    for (year, percent in years, fixed_array(25, 50, 75)) {
        if (city().start_year + year == city().year) {
            return percent
        }
    }
    return 0
}

function goal_behind(goal : WinGoal; value, percent : int) : bool {
    return goal.target != 0 && value < percent * goal.target / 100
}

function milestone_change(rating : int) : int {
    let percent = milestone_percent()
    if (percent == 0) {
        return 0
    }
    let win & = unsafe(win_criteria())
    if (goal_behind(win.culture, city().culture_rating, percent)
        || goal_behind(win.prosperity, city().prosperity_rating, percent)
        || goal_behind(win.monuments, city().monument_rating, percent)
        || goal_behind(win.kingdom, rating, percent)
        || goal_behind(win.population, population().current, percent)) {
        kingdom().kingdom_milestone_penalty = MILESTONE_PENALTY
        return -MILESTONE_PENALTY
    }
    return MILESTONE_BONUS
}

[script_call]
function kingdom_year() {
    if (city().open_play) {
        kingdom().rating = OPEN_PLAY_RATING
        return
    }
    kingdom().kingdom_salary_penalty = 0
    kingdom().kingdom_milestone_penalty = 0
    kingdom().kingdom_ignored_request_penalty = 0

    var rating = kingdom().rating + yearly_decay() + finance_change() + salary_change()
    rating += milestone_change(rating)
    kingdom().kingdom_change = int(
        rating < kingdom().rating_last_year ? RatingChange.dropping
        : rating == kingdom().rating_last_year ? RatingChange.stalling
        : RatingChange.rising
    )
    kingdom().change_rating(rating - kingdom().rating)
    kingdom().rating_last_year = kingdom().rating
}

[script_call]
function ra_complex_year() {
    if (city_temple_complex_id(int(BuildingType.temple_complex_ra)) != 0) {
        kingdom().change_rating(RA_COMPLEX_BONUS)
    }
}
