module tombs shared public

require tests/monuments public

let TOMB_SITE = int2(40)
let ROBBER_CREATED = 120
let FUNERAL_CREATED = 0
let FUNERAL_GOING = 1
let FUNERAL_ARRIVED = 2
let FUNERAL_ABORT = 3
let REMAKE_ROBBERS = "gameplay_change_tomb_robber_remake"
let FULL_LAMPS = 5000
let LAST_BUILDING = 2000

function prepare_tomb_site(kind : BuildingType; tile : int2) {
    test_royal_tomb_paint_site(kind, tile.x, tile.y)
}

function tomb_fits(kind : BuildingType; tile : int2) : bool {
    return test_royal_tomb_can_place(kind, tile.x, tile.y) != 0
}

function place_royal_tomb(kind : BuildingType; tile : int2; parts : int) : int {
    allow_building(kind)
    prepare_tomb_site(kind, tile)
    return place_free_monument(kind, tile, parts)
}

function check_royal_tomb(kind : BuildingType; second : int2; parts, stages, rating : int) {
    start_monument_city()
    check_equal(test_building_place(kind, TOMB_SITE), 0, "{kind} without cliffs")
    let tomb = place_royal_tomb(kind, TOMB_SITE, parts)
    prepare_tomb_site(kind, second)
    check(tomb_fits(kind, second), "the second site of {kind}")
    check_no_second(kind, second)
    check_equal(building_at(tomb).monument_stages, stages, "the stages of {kind}")
    check_finishes(tomb)
    check_equal(monument_rating_for([kind]), rating, "the rating of {kind}")
}

function place_finished(kind : BuildingType; tile : int2) : int {
    allow_building(kind)
    let tomb = test_building_place(kind, tile)
    if (!check_building_placed(tomb, kind)) {
        panic("no tomb to test")
    }
    check_finishes(tomb)
    return tomb
}

function find_carried(kind : BuildingType) : int {
    for (id in range(1, LAST_BUILDING)) {
        if (building_at(id) != null && building_at(id).building_type == kind && test_monument_is_preexisting(id) != 0) {
            return id
        }
    }
    return 0
}

function ask_for_linen(loads, delivered : int) {
    test_burial_provisions_clear()
    check(test_burial_provisions_set(Resource.linen, loads), "the provisions want {loads} loads of linen")
    test_burial_provisions_force_dispatched(Resource.linen, delivered)
}

function linen_delivered() : int {
    return scenario_burial_provisions_dispatched(int(Resource.linen))
}

function start_robber(tomb : int) : int {
    let robber = send_tomb_robber(true)
    if (!check(figure_is_valid(robber), "a tomb robber comes")) {
        panic("no tomb robber to test")
    }
    test_figure_set_action(robber, ROBBER_CREATED)
    test_figure_action_perform(robber)
    if (tomb != 0) {
        check_equal(figure_at(robber).destination_building_id, tomb, "the tomb of the robber")
        check_equal(test_figure_get_action(robber), game_feature_get_bool(REMAKE_ROBBERS) ? 121 : 9, "the robber goes to the tomb")
    }
    return robber
}

function check_theft(robber, penalty : int) {
    test_kingdom_set_rating(50)
    let delivered = linen_delivered()
    check(plunder_tomb(robber), "the robber plunders the tomb")
    check_equal(linen_delivered(), delivered - 1, "the linen after the theft")
    check_equal(test_kingdom_rating(), 50 - penalty, "the kingdom rating after the theft")
}

function theft_penalty() : int {
    return game_feature_get_bool(REMAKE_ROBBERS) ? 10 : game_difficulty() + 1
}

function start_funeral(tomb : int) : int {
    let procession = spawn_funerals(true)
    if (!check(figure_is_valid(procession), "a funeral procession comes")) {
        panic("no funeral to test")
    }
    check_equal(figure_at(procession).figure_type, FigureType.funeral_walker, "the figure of the funeral")
    test_figure_set_action(procession, FUNERAL_CREATED)
    test_figure_action_perform(procession)
    check_equal(figure_at(procession).destination_building_id, tomb, "the tomb of the funeral")
    check_equal(test_figure_get_action(procession), FUNERAL_GOING, "the funeral goes to the tomb")
    return procession
}

function part_stage(tomb, part : int) : int {
    return test_royal_tomb_part_stage(tomb, part)
}

function part_worker(tomb, part : int) : int {
    return test_royal_tomb_part_worker(tomb, part)
}

function site_for(trade : FigureType; stage : int = -1) : int {
    return test_royal_tomb_find_work(trade, stage)
}

function cut_first_chamber(tomb : int) {
    test_royal_tomb_set_lamp_stock(tomb, FULL_LAMPS)
    let mason = test_royal_tomb_attach_worker(tomb, FigureType.stonemason)
    check(mason != 0 && part_worker(tomb, 0) == mason, "a stonemason in the first chamber of the tomb {tomb}")
    check(test_royal_tomb_work(mason, LONGEST_WORK) > 0, "the stonemason cuts the first chamber of the tomb {tomb}")
    check_equal(part_stage(tomb, 0), 2, "the stage of the first chamber of the tomb {tomb}")
}

function stock_guild(guild, workers, clay, paint : int) {
    test_building_set_workers(guild, workers)
    building_at(guild).consume_resource(Resource.clay, building_at(guild).stored_resource(Resource.clay) - clay)
    building_at(guild).consume_resource(Resource.paint, building_at(guild).stored_resource(Resource.paint) - paint)
}

function guild_artisan(guild : int) : int {
    let artisan = test_building_figure_id(guild, int(BuildingSlot.service))
    return figure_at(artisan) != null && figure_at(artisan).figure_type == FigureType.tomb_artisan ? artisan : 0
}
