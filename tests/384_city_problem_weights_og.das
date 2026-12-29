require tests/integral_test

// OG figure_phrase_city_weights (figure/figure_phrase.c): 0/1/4/6/8 weights of the eight city problems, the
// labour pair cancelling its calm side, a defended invasion repeating the food weight and a fired favour invasion
// zeroing the kingdom weight.

// want: the eight weights, their sum and whether the city has nothing to say.
function check_weights(city : CityProblem; want, what : string) {
    set_city_problem(city)
    check_equal(test_city_problem_weights(), want, "the weights of a {what} city")
}

[export]
function run_test() {
    check_weights(CALM_CITY, "1,1,1,0,1,1,1,1,7,1", "calm")
    check_weights(CRISIS_CITY, "8,6,8,8,4,8,0,6,48,0", "crisis")
    check_weights(DEFENDED_CITY, "1,4,4,0,1,1,8,1,20,0", "defended")
    check_weights(CityProblem(health = 100, food_supply_months = 12, favour_army_sent = true, lowest_god_mood = 100,
        kingdom_rating = 0, average_entertainment = 100), "1,1,1,0,1,0,1,1,6,1", "city that sent troops, calm")
    check_weights(CityProblem(health = 20, food_supply_months = 1, workers_allocated = 80, workers_needed = 100,
        lowest_god_mood = 30, kingdom_rating = 39, population = 100, workers_unemployed = 17,
        average_entertainment = 19), "6,4,1,6,4,4,6,4,35,0", "city at the edges, troubled")
}
