require tests/integral_test

// OG figure_phrase_determine: walkers' own phrases by their state, with the advisor group (OG advisor ids) and the
// speech file of OG phrase_names_walkers. A phrase is "group:phrase:file".

let CONSTABLE_ROAMING = 72
let ROAMING = 125
let RETURNING = 126
let DOCKER_IDLING = 0
let TAXES = 3
let FOOD = 1

function check_phrase(walker : int; want, what : string) {
    check_equal(test_figure_phrase(walker), want, what)
}

function check_constable() {
    let constable = create_figure(FigureType.constable)
    test_figure_set_phrase_state(constable, CONSTABLE_ROAMING, 50)
    check_phrase(constable, "0:10:police_e01.wav", "a constable, low crime")
    test_figure_set_phrase_state(constable, CONSTABLE_ROAMING, 150)
    check_phrase(constable, "13:11:police_e02.wav", "a constable, crime")

    // Third call: the phrase sequence is 3, a fight says 14 + 3.
    test_figure_set_phrase_state(constable, CONSTABLE_ROAMING, 0)
    let tile = figure_get_tile(constable)
    create_figure(FigureType.robber, tile)
    check_equal(test_figure_combat_attack_at(constable, tile.x, tile.y), 1, "the constable fights a robber on its tile")
    check_phrase(constable, "0:17:police_e08.wav", "a constable in a fight")
}

[export]
function run_test() {
    set_feature("gameplay_change_walker_phrases_remake", false)
    test_ensure_city_session()
    test_city_problem_calm()
    check_constable()

    let seeker = create_figure(FigureType.labor_seeker)
    test_city_problem_set("unemployment_percentage", 10)
    check_phrase(seeker, "0:10:labor_e01.wav", "a labor seeker, unemployment")
    test_city_problem_set("unemployment_percentage", 0)
    test_city_problem_set("workers_needed", 10)
    check_phrase(seeker, "0:11:labor_e02.wav", "a labor seeker, workers needed")
    test_city_problem_set("workers_needed", 0)

    let taxman = create_figure(FigureType.tax_collector)
    test_figure_set_phrase_state(taxman, 0, 8)
    check_phrase(taxman, "12:11:taxman_e02.wav", "a tax collector, rich houses")
    test_figure_set_phrase_state(taxman, 0, 1)
    check_phrase(taxman, "12:12:taxman_e03.wav", "a tax collector, some houses")

    let immigrant = create_figure(FigureType.immigrant)
    check_phrase(immigrant, "0:1:Immigrant_e02.wav", "the first phrase of an immigrant")
    check_phrase(immigrant, "0:2:Immigrant_e03.wav", "the second phrase of an immigrant")
    check_phrase(immigrant, "0:0:Immigrant_e01.wav", "the third phrase of an immigrant")

    let emigrant = create_figure(FigureType.emigrant)
    test_city_problem_set("low_mood_cause", TAXES)
    check_phrase(emigrant, "12:2:Emigrant_e03.wav", "an emigrant, taxes")
    test_city_problem_set("low_mood_cause", FOOD)
    check_phrase(emigrant, "1:1:Emigrant_e02.wav", "an emigrant, food")
    test_city_problem_set("low_mood_cause", 0)
    check_phrase(emigrant, "1:3:Emigrant_e04.wav", "an emigrant, no cause")

    let trader = create_figure(FigureType.market_trader)
    test_figure_set_phrase_state(trader, ROAMING, 0)
    check_phrase(trader, "6:1:mkt_seller_e02.wav", "a market trader, roaming")
    test_figure_set_phrase_state(trader, RETURNING, 0)
    check_phrase(trader, "6:0:mkt_seller_e01.wav", "a market trader, returning")

    // OG gives a protester and a docker close to its dock no phrase at all.
    check_phrase(create_figure(FigureType.protester), "0:-1:", "a protester")
    let docker = create_figure(FigureType.docker)
    test_figure_set_phrase_state(docker, DOCKER_IDLING, 0)
    check_phrase(docker, "0:-1:", "an idle docker")
}
