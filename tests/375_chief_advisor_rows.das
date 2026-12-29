require tests/integral_test

// OG window/advisor/chief.c: the texts (group 61), the fonts and the numbers of the chief advisor's rows by the
// values of the city.

let RED = 0
let WHITE = 1
let GREEN = 2
let NUMBER_NONE = 0
let NUMBER_PLAIN = 1
let NUMBER_PERCENT = 2
let NUMBER_MONEY = 3
let ANY = INT_MIN

struct Row {
    text : int
    tone : int = ANY
    cause_text : int = ANY
    number : int = ANY
    number_kind : int = ANY
    suffix_group : int = ANY
    suffix_text : int = ANY
    second_text : int = ANY
}

function check_field(got, want : int; what : string) {
    if (want != ANY) {
        check_equal(got, want, what)
    }
}

function check_row(topic : AdvisorCommentTopic; city : table<string; int>; want : Row) {
    let what = "{topic} of {set_advised_city(city)}"
    let row & = unsafe(chief_row(topic))
    check_equal(row.text, want.text, "the text, {what}")
    check_field(row.tone, want.tone, "the tone, {what}")
    check_field(row.cause_text, want.cause_text, "the text of the cause, {what}")
    check_field(row.number, want.number, "the number, {what}")
    check_field(row.number_kind, want.number_kind, "the kind of the number, {what}")
    check_field(row.suffix_group, want.suffix_group, "the group of the suffix, {what}")
    check_field(row.suffix_text, want.suffix_text, "the text of the suffix, {what}")
    check_field(row.second_text, want.second_text, "the second text, {what}")
}

function check_row(topic : AdvisorCommentTopic; want : Row) {
    var ordinary : table<string; int>
    check_row(topic, ordinary, want)
}

function check_sentiment() {
    let topic = AdvisorCommentTopic.sentiment
    check_row(topic, { "sentiment" => 0 }, Row(text = 20, tone = RED, cause_text = -1))
    check_row(topic, { "sentiment" => 0, "low_mood_cause" => 1 }, Row(text = 20, cause_text = 33))
    check_row(topic, { "sentiment" => 29, "low_mood_cause" => 2 }, Row(text = 23, tone = RED, cause_text = 33))
    check_row(topic, { "sentiment" => 45 }, Row(text = 25, tone = WHITE, cause_text = -1))
    check_row(topic, { "sentiment" => 50, "low_mood_cause" => 3 }, Row(text = 26, tone = GREEN, cause_text = -1))
    check_row(topic, { "sentiment" => 99 }, Row(text = 30))
    check_row(topic, { "sentiment" => 100 }, Row(text = 31, tone = GREEN))
}

function check_migration() {
    let topic = AdvisorCommentTopic.migration
    check_row(topic, { "enemies" => 4 }, Row(text = 43, tone = RED))
    check_row(topic, { "newcomers" => 5, "room_in_houses" => 0 }, Row(text = 44, tone = GREEN))
    check_row(topic, { "room_in_houses" => 0 }, Row(text = 45, tone = RED))
    check_row(topic, { "migration_percentage" => 79, "no_immigration_cause" => 2 }, Row(text = 48))
    check_row(topic, { "migration_percentage" => 80 }, Row(text = 44))
}

function check_employment() {
    let topic = AdvisorCommentTopic.employment
    check_row(topic, { "unemployment_percentage" => 18 }, Row(text = 76, tone = RED, number = 18,
        number_kind = NUMBER_PERCENT))
    check_row(topic, { "unemployment_percentage" => 17 }, Row(text = 77, tone = WHITE))
    check_row(topic, { "unemployment_percentage" => 11 }, Row(text = 77))
    check_row(topic, { "unemployment_percentage" => 10 }, Row(text = 78, tone = GREEN))
    check_row(topic, { "unemployment_percentage" => 6 }, Row(text = 78))
    check_row(topic, { "unemployment_percentage" => 5, "workers_needed" => 6 }, Row(text = 79, number = 5,
        number_kind = NUMBER_PERCENT))
    check_row(topic, { "unemployment_percentage" => 5, "workers_needed" => 5 }, Row(text = 84,
        number_kind = NUMBER_NONE))
    check_row(topic, { "workers_needed" => 21 }, Row(text = 80, tone = RED, number = 21, number_kind = NUMBER_PLAIN,
        suffix_group = 8, suffix_text = 13))
    check_row(topic, { "workers_needed" => 20 }, Row(text = 81, tone = WHITE))
    check_row(topic, { "workers_needed" => 11 }, Row(text = 81))
    check_row(topic, { "workers_needed" => 10 }, Row(text = 82, tone = GREEN))
    check_row(topic, { "workers_needed" => 6 }, Row(text = 82))
    check_row(topic, { "workers_needed" => 0 }, Row(text = 84))
}

function check_health() {
    let topic = AdvisorCommentTopic.health
    check_row(topic, { "health" => 0 }, Row(text = 103, tone = RED))
    check_row(topic, { "health" => 19 }, Row(text = 104, tone = RED))
    check_row(topic, { "health" => 20 }, Row(text = 105, tone = WHITE))
    check_row(topic, { "health" => 30 }, Row(text = 106, tone = GREEN))
    check_row(topic, { "health" => 100 }, Row(text = 113))
}

function check_food_consumption() {
    let topic = AdvisorCommentTopic.food_consumption
    check_row(topic, { "food_supply_percentage" => 151 }, Row(text = 13, tone = GREEN))
    check_row(topic, { "food_supply_percentage" => 150 }, Row(text = 14))
    check_row(topic, { "food_supply_percentage" => 111 }, Row(text = 14))
    check_row(topic, { "food_supply_percentage" => 110 }, Row(text = 15))
    check_row(topic, { "food_supply_percentage" => 96 }, Row(text = 15))
    check_row(topic, { "food_supply_percentage" => 95 }, Row(text = 16, tone = GREEN))
    check_row(topic, { "food_supply_percentage" => 86 }, Row(text = 16))
    check_row(topic, { "food_supply_percentage" => 85 }, Row(text = 17, tone = WHITE))
    check_row(topic, { "food_supply_percentage" => 71 }, Row(text = 17))
    check_row(topic, { "food_supply_percentage" => 70 }, Row(text = 18, tone = RED))
    check_row(topic, { "food_supply_percentage" => 1600, "population" => 1000 }, Row(text = 13))
    check_row(topic, { "food_supply_percentage" => 700, "population" => 1000 }, Row(text = 18))
    check_row(topic, { "food_supply_percentage" => 500, "population" => 0 }, Row(text = 18, tone = RED))
}

function check_food_stocks() {
    let topic = AdvisorCommentTopic.food_stocks
    check_row(topic, { "kingdom_supplies_grain" => 1, "food_supply_months" => 0 }, Row(text = 94))
    check_row(topic, { "food_supply_months" => 0 }, Row(text = 95, tone = RED))
    check_row(topic, { "food_supply_months" => 2, "food_stored_total" => 40 }, Row(text = 96, tone = WHITE))
    check_row(topic, { "food_supply_months" => 2, "food_stored_total" => 50 }, Row(text = 98, number = 2,
        suffix_group = 8, suffix_text = 5))
}

function check_religion() {
    let topic = AdvisorCommentTopic.religion
    check_row(topic, Row(text = 133, tone = GREEN))
    check_row(topic, { "god_mood0" => 71 }, Row(text = 134))
    check_row(topic, { "god_mood0" => 70 }, Row(text = 133))
    check_row(topic, { "god_mood0" => 71, "god_mood1" => 80 }, Row(text = 135))
    check_row(topic, { "god_mood0" => 71, "god_mood1" => 80, "god_mood2" => 90 }, Row(text = 136))
    check_row(topic, { "god_mood0" => 71, "god_mood1" => 80, "god_mood2" => 90, "god_mood3" => 99 }, Row(text = 137))
    check_row(topic, { "god_mood2" => 29 }, Row(text = 131, tone = GREEN))
    check_row(topic, { "god_mood2" => 30 }, Row(text = 133))
    check_row(topic, { "god_mood2" => 19 }, Row(text = 132, tone = WHITE))
    check_row(topic, { "god_mood0" => 25, "god_mood1" => 25 }, Row(text = 129))
    check_row(topic, { "god_mood0" => 25, "god_mood1" => 25, "god_mood4" => 25 }, Row(text = 127))
    check_row(topic, { "god_mood0" => 25, "god_mood1" => 5, "god_mood4" => 25 }, Row(text = 128))
    check_row(topic, { "god_mood0" => 25, "god_mood1" => 25, "god_mood3" => 25, "god_mood4" => 25 }, Row(text = 125))
    check_row(topic, { "god_mood0" => 0, "god_mood1" => 25, "god_mood2" => 25, "god_mood3" => 25, "god_mood4" => 25 },
        Row(text = 126))
}

function check_finances() {
    let topic = AdvisorCommentTopic.finances
    check_row(topic, { "taxes_collected" => 50, "taxes_uncollected" => 100 }, Row(text = 151, tone = WHITE,
        number_kind = NUMBER_NONE))
    check_row(topic, { "taxes_collected" => 100, "taxes_uncollected" => 100, "treasury" => 1500 }, Row(text = 152,
        tone = GREEN, number = 500, number_kind = NUMBER_MONEY))
    check_row(topic, { "treasury" => 700 }, Row(text = 154, tone = WHITE, number = 300))
    check_row(topic, Row(text = 153, tone = GREEN))
}

function check_crime() {
    let topic = AdvisorCommentTopic.crime
    check_row(topic, Row(text = 163, number_kind = NUMBER_NONE))
    check_row(topic, { "crimes_this_month" => 1, "gold_stolen_this_month" => 40 }, Row(text = 162, number = 40,
        suffix_group = 61, suffix_text = 164))
    check_row(topic, { "crimes_this_month" => 2 }, Row(text = 161, tone = GREEN))
    check_row(topic, { "crimes_this_month" => 4 }, Row(text = 161))
    check_row(topic, { "crimes_this_month" => 5 }, Row(text = 160, tone = WHITE))
    check_row(topic, { "crimes_this_month" => 9 }, Row(text = 160))
    check_row(topic, { "crimes_this_month" => 10 }, Row(text = 159, tone = RED))
}

function check_military() {
    let topic = AdvisorCommentTopic.military
    check_row(topic, { "kingdom_soldiers" => 2, "enemies" => 3 }, Row(text = 174, tone = RED))
    check_row(topic, { "enemies" => 3, "invasion_running" => 1 }, Row(text = 173))
    check_row(topic, { "invasion_running" => 1, "troops_away" => 1 }, Row(text = 172))
    check_row(topic, { "troops_away" => 1, "troops_requested" => 1 }, Row(text = 176, tone = GREEN))
    check_row(topic, { "troops_requested" => 1 }, Row(text = 175))
    check_row(topic, Row(text = 171))
    check_row(topic, { "soldiers" => -1 }, Row(text = 170))
}

function check_kingdom() {
    let topic = AdvisorCommentTopic.kingdom
    check_row(topic, Row(text = 187))
    check_row(topic, { "requests_waiting" => 1 }, Row(text = 186))
    check_row(topic, { "requests_waiting" => 2 }, Row(text = 186))
    check_row(topic, { "requests_waiting" => 3 }, Row(text = 185))
    check_row(topic, { "requests_waiting" => 4 }, Row(text = 185))
    check_row(topic, { "requests_waiting" => 5 }, Row(text = 184))
    check_row(topic, { "requests_waiting" => 9 }, Row(text = 184))
}

function check_nilometer() {
    let topic = AdvisorCommentTopic.nilometer
    check_row(topic, { "flood_quality" => 0 }, Row(text = 192, tone = RED, second_text = -1))
    check_row(topic, { "flood_quality" => 1, "flood_month" => 3 }, Row(text = 193, tone = WHITE, second_text = 207))
    check_row(topic, { "flood_quality" => 20 }, Row(text = 193))
    check_row(topic, { "flood_quality" => 21, "flood_month" => 0 }, Row(text = 194, tone = GREEN, second_text = 204))
    check_row(topic, { "flood_quality" => 100 }, Row(text = 197))
}

[export]
function run_test() {
    test_ensure_city_session()
    check_sentiment()
    check_migration()
    check_employment()
    check_health()
    check_food_consumption()
    check_food_stocks()
    check_religion()
    check_finances()
    check_crime()
    check_military()
    check_kingdom()
    check_nilometer()
    test_advisor_state_clear()
}
