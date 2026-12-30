require tests/events
require tests/frogs

let CREATED = 120
let GOING_TO_HOUSE = 121
let DAY_TICKS = 816

function check_walk(frog, action : int) {
    test_figure_set_action(frog, action)
    test_figure_update_animation(frog)
    check_equal(figure_get_anim_key(frog), "walk", "the animation of the action {action}")
}

function curse_until_frogs() {
    for (_ in range(40)) {
        if (test_plagues_frogs_countdown() != 6 * DAY_TICKS) {
            test_run_console_command("god_major_curse {int(God.god_ptah)}")
        }
    }
}

function create_hut(tile : int2; people : int) : int {
    let hut = create_building(BuildingType.house_crude_hut, tile)
    check(test_house_set_population(hut, people) > 0, "people in the hut")
    return hut
}

function check_infested(hut : int) {
    infest_house(hut)
    check(house_frog_days(hut) >= 1, "the hut has frogs")
    check_equal(house_population(hut), 0, "people in the hut with frogs")
    check_equal(int(building_at(hut).house_room), 0, "the room in the hut with frogs")
    check(!building_at(hut).is_vacant_lot, "the hut with frogs is no vacant lot")
    test_house_add_population(hut, 3)
    check_equal(house_population(hut), 0, "nobody moves into the hut with frogs")
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(50000)
    let frog = create_figure(FigureType.frog)
    check_equal(figure_get_type(frog), int(FigureType.frog), "the type of the frog")
    check_walk(frog, GOING_TO_HOUSE)
    check_walk(frog, CREATED)
    city_remove_figures(int(FigureType.frog))

    curse_until_frogs()
    check_equal(test_plagues_frogs_countdown(), 6 * DAY_TICKS, "the countdown after the curse of Ptah")

    let happy = create_hut(map_center(), 20)
    test_house_set_happiness(happy, 50)
    fire_event(ChainEvent(kind = EventType.frogs, amount = 3))
    check_equal(test_plagues_frogs_countdown(), 3 * DAY_TICKS, "the countdown after the event")
    check_equal(test_house_happiness(happy), 35, "the happiness after the event")

    test_run_console_command("frog_plague")
    check_equal(test_plagues_frogs_countdown(), 6 * DAY_TICKS, "the countdown after the command")

    let hut = create_hut(map_center() + int2(4, 0), 8)
    check_infested(hut)
    let days = house_frog_days(hut)
    save_and_load("test_frog_plague.svx")
    check_equal(house_frog_days(hut), days, "the days of the frogs after loading")
}
