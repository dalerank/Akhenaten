require tests/integral_test

// OG window/advisor_comments.c: the text (group 61) and the advisor of a comment window by the values of the city,
// and the chief advisor's rows that open no comment (chief_advisor_button_row).

function check_text(topic : AdvisorCommentTopic; city : table<string; int>; text : int) : string {
    let what = "{topic} of {set_advised_city(city)}"
    check_equal(chief_comment(topic).text, text, "the comment, {what}")
    return what
}

function check_comment(topic : AdvisorCommentTopic; city : table<string; int>; text : int) {
    check_text(topic, city, text)
}

function check_comment(topic : AdvisorCommentTopic; city : table<string; int>; text : int; advisor : Advisor) {
    let what = check_text(topic, city, text)
    check_equal(chief_comment(topic).advisor, advisor, "the advisor of the comment, {what}")
}

function check_comment(topic : AdvisorCommentTopic; text : int; advisor : Advisor) {
    var ordinary : table<string; int>
    check_comment(topic, ordinary, text, advisor)
}

function check_comment(topic : AdvisorCommentTopic; text : int) {
    var ordinary : table<string; int>
    check_text(topic, ordinary, text)
}

function check_opens(topic : AdvisorCommentTopic; city : table<string; int>; opens : bool) {
    let what = "{topic} of {set_advised_city(city)}"
    check_equal(chief_advisor_row_opens_comment(int(topic)), opens, "a comment opens, {what}")
}

function check_sentiment() {
    let topic = AdvisorCommentTopic.sentiment
    check_comment(topic, { "sentiment" => 30, "low_mood_cause" => 1 }, 38, Advisor.population)
    check_comment(topic, { "sentiment" => 49, "low_mood_cause" => 2 }, 39, Advisor.labor)
    check_comment(topic, { "sentiment" => 10, "low_mood_cause" => 3 }, 40, Advisor.financial)
    check_comment(topic, { "sentiment" => 60, "low_mood_cause" => 3 }, 42, Advisor.none)
    check_comment(topic, { "sentiment" => 100 }, -1)
    check_opens(topic, { "sentiment" => 100 }, false)
    check_opens(topic, { "sentiment" => 99 }, true)
}

function check_migration() {
    let topic = AdvisorCommentTopic.migration
    check_comment(topic, { "no_immigration_cause" => 1 }, 71, Advisor.labor)
    check_comment(topic, { "no_immigration_cause" => 2 }, 72, Advisor.population)
    check_comment(topic, { "room_in_houses" => 0 }, 69, Advisor.population)
    check_opens(topic, { "enemies" => 2, "kingdom_soldiers" => 2 }, false)
    check_opens(topic, { "enemies" => 3 }, true)
}

function check_employment() {
    let topic = AdvisorCommentTopic.employment
    check_comment(topic, { "unemployment_percentage" => 5, "workers_needed" => 5 }, 93, Advisor.labor)
    check_comment(topic, { "unemployment_percentage" => 18 }, 85)
    check_comment(topic, { "unemployment_percentage" => 17 }, 86)
    check_comment(topic, { "unemployment_percentage" => 11 }, 86)
    check_comment(topic, { "unemployment_percentage" => 10 }, 87)
    check_comment(topic, { "unemployment_percentage" => 6 }, 87)
    check_comment(topic, { "unemployment_percentage" => 1, "workers_needed" => 6 }, 88)
    check_comment(topic, { "workers_needed" => 21 }, 89)
    check_comment(topic, { "workers_needed" => 11 }, 90)
    check_comment(topic, { "workers_needed" => 6 }, 91)
}

function check_food_stocks() {
    let topic = AdvisorCommentTopic.food_stocks
    check_comment(topic, { "food_supply_months" => 0 }, 99, Advisor.population)
    check_comment(topic, { "food_supply_months" => 1, "food_stored_total" => 49 }, 100)
    check_comment(topic, { "food_supply_months" => 1, "food_stored_total" => 50 }, 102)
}

function check_food_consumption() {
    let topic = AdvisorCommentTopic.food_consumption
    check_comment(topic, { "food_supply_percentage" => 151 }, 217, Advisor.population)
    check_comment(topic, { "food_supply_percentage" => 150 }, 216)
    check_comment(topic, { "food_supply_percentage" => 110 }, 215)
    check_comment(topic, { "food_supply_percentage" => 95 }, 214)
    check_comment(topic, { "food_supply_percentage" => 85 }, 213)
    check_comment(topic, { "food_supply_percentage" => 70 }, 212)
    check_comment(topic, { "population" => 0 }, 212)
}

function check_religion() {
    let topic = AdvisorCommentTopic.religion
    check_comment(topic, 146, Advisor.religion)
    check_comment(topic, { "god_mood0" => 61 }, 147)
    check_comment(topic, { "god_mood0" => 60 }, 146)
    check_comment(topic, { "god_mood0" => 61, "god_mood1" => 61 }, 148)
    check_comment(topic, { "god_mood0" => 61, "god_mood1" => 61, "god_mood2" => 61 }, -1)
    check_comment(topic, { "god_mood3" => 39 }, 144)
    check_comment(topic, { "god_mood3" => 40 }, 146)
    check_comment(topic, { "god_mood3" => 19 }, 145)
    check_comment(topic, { "god_mood0" => 39, "god_mood3" => 39 }, 142)
    check_comment(topic, { "god_mood0" => 39, "god_mood1" => 39, "god_mood3" => 39 }, 140)
    check_comment(topic, { "god_mood0" => 39, "god_mood1" => 39, "god_mood2" => 39, "god_mood3" => 39 }, 138)
    check_comment(topic, { "god_mood0" => 10, "god_mood1" => 39, "god_mood2" => 39, "god_mood3" => 39 }, 139)
}

function check_health() {
    let topic = AdvisorCommentTopic.health
    check_comment(topic, { "health" => 55 }, 119, Advisor.health)
}

function check_finances() {
    let topic = AdvisorCommentTopic.finances
    check_comment(topic, { "taxes_collected" => 99, "taxes_uncollected" => 100 }, 155, Advisor.financial)
    check_comment(topic, { "taxes_collected" => 100, "taxes_uncollected" => 100, "treasury" => 1001 }, 156)
    check_comment(topic, 157)
    check_comment(topic, { "treasury" => 999 }, 158)
}

function check_crime() {
    let topic = AdvisorCommentTopic.crime
    check_comment(topic, 169, Advisor.financial)
    check_comment(topic, { "crimes_this_month" => 1 }, 168)
    check_comment(topic, { "crimes_this_month" => 2 }, 167)
    check_comment(topic, { "crimes_this_month" => 5 }, 166)
    check_comment(topic, { "crimes_this_month" => 10 }, 165)
}

function check_military() {
    let topic = AdvisorCommentTopic.military
    check_comment(topic, { "kingdom_soldiers" => 1 }, 181, Advisor.military)
    check_comment(topic, { "enemies" => 1 }, 180)
    check_comment(topic, { "invasion_running" => 1 }, 179)
    check_comment(topic, { "troops_away" => 1, "troops_requested" => 1 }, 183)
    check_comment(topic, { "troops_requested" => 1 }, 182)
    check_comment(topic, 178)
    check_comment(topic, { "soldiers" => -1 }, 177)
}

function check_kingdom() {
    let topic = AdvisorCommentTopic.kingdom
    check_comment(topic, 191, Advisor.kingdom)
    check_comment(topic, { "requests_waiting" => 2 }, 190)
    check_comment(topic, { "requests_waiting" => 3 }, 189)
    check_comment(topic, { "requests_waiting" => 4 }, 189)
    check_comment(topic, { "requests_waiting" => 5 }, 188)
}

function check_nilometer() {
    let topic = AdvisorCommentTopic.nilometer
    check_comment(topic, { "flood_quality" => 0 }, 198, Advisor.population)
    check_comment(topic, { "flood_quality" => 50 }, 201)
}

[export]
function run_test() {
    test_ensure_city_session()
    check_sentiment()
    check_migration()
    check_employment()
    check_food_stocks()
    check_food_consumption()
    check_religion()
    check_health()
    check_finances()
    check_crime()
    check_military()
    check_kingdom()
    check_nilometer()
    test_advisor_state_clear()
}
