require tests/monuments

let CARPENTER = FigureType.carpenter
let READY = 400
let LOAD = 100
let FINISHED_OBELISK = 5

let ON_THE_WAY = fixed_array(1, 2, 4)

function send_carpenter(guild, progress : int) : int {
    building_at(guild).progress = progress
    let before = test_count_figures(CARPENTER)
    test_building_call(guild, "spawn_figure")
    return test_count_figures(CARPENTER) - before
}

function timber(guild : int) : int {
    return building_at(guild).stored_resource(Resource.timber)
}

[export]
function run_test() {
    test_ensure_city_session()
    test_set_treasury(100000)
    let center = map_center()
    let guild = create_building(BuildingType.carpenters_guild, center)
    test_building_force_road_access(guild)
    test_building_set_workers(guild, 8)
    check_equal(int(building_at(guild).num_workers), 8, "workers of the guild")
    building_at(guild).store_resource(Resource.timber, 2 * LOAD)
    stock_yard(Resource.granite, 100, center + int2(6, 0))
    let obelisk = create_building(BuildingType.small_obelisk, center + int2(10, 0))
    test_monument_set_phase(obelisk, 0)
    check_equal(send_carpenter(guild, 0), 0, "carpenters before the work is done")

    building_at(guild).progress = 0
    for (_ in range(80)) {
        test_building_update_day(guild)
    }
    check_equal(int(building_at(guild).progress), READY, "the work after 80 days")

    let stock = timber(guild)
    check_equal(send_carpenter(guild, READY), 1, "carpenters when the work is done")
    check_equal(timber(guild), stock - LOAD, "timber after a carpenter has left")
    check_equal(int(building_at(guild).progress), 0, "the work after a carpenter has left")
    let action = figure_get_action_state(figures_of(CARPENTER)[0])
    check(has_value(ON_THE_WAY, action), "the carpenter goes to the monument, action {action}")

    test_monument_set_phase(obelisk, FINISHED_OBELISK)
    building_at(guild).store_resource(Resource.timber, LOAD)
    for (carpenter in figures_of(CARPENTER)) {
        test_figure_kill(carpenter)
    }
    test_pump_frames(2)
    check_equal(send_carpenter(guild, READY), 0, "carpenters for statues")
}
