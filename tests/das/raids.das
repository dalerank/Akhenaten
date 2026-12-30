module raids shared public

require tests/integral_test public

let LOOKS_FOR_PREY = 25
let LAST_RAID_ACTION = 28

struct Raid {
    beast : FigureType
    god : God
    temple : BuildingType
    feature : string
}

function start_raid_city() {
    test_reload_city_session()
    test_set_treasury(50000)
}

function start_cursed_city(raid : Raid; feature : bool) {
    start_raid_city()
    set_feature(raid.feature, false)
    raid.curse()
    city_remove_figures(int(raid.beast))
    set_feature(raid.feature, feature)
}

function curse(raid : Raid) {
    test_run_console_command("god_major_curse {int(raid.god)}")
}

function beasts_after_curses(raid : Raid; curses : int) : int {
    city_remove_figures(int(raid.beast))
    for (_ in range(curses)) {
        if (test_count_figures(raid.beast) == 0) {
            raid.curse()
        }
    }
    return test_count_figures(raid.beast)
}

function check_raid_from(raid : Raid; temple : BuildingType; curses : int) {
    raid.start_cursed_city(true)
    allow_building(temple)
    create_building(temple)
    check(raid.beasts_after_curses(curses) > 0, "{raid.beast} from {temple}")
}

function check_no_raid(raid : Raid; what : string) {
    check_equal(raid.beasts_after_curses(12), 0, "{raid.beast} {what}")
}

function start_raid(raid : Raid; tile : int2; days : int) : int {
    let beast = create_figure(raid.beast, tile)
    check(test_animal_start_raid(beast, days), "{raid.beast} starts a raid")
    return beast
}

function check_raid(raid : Raid) {
    start_raid_city()
    let land = test_find_buildable_tile(BuildingType.house_crude_hut)
    let ostrich = create_figure(FigureType.ostrich, land + int2(1, 0))
    let enemy = create_figure(FigureType.enemy_hyksos_swordman, land + int2(3, 0))
    let beast = raid.start_raid(land + int2(2, 0), 8)
    let action = figure_get_action_state(beast)
    check(action >= LOOKS_FOR_PREY && action <= LAST_RAID_ACTION, "{raid.beast} is on a raid, action {action}")
    test_figure_set_action(beast, LOOKS_FOR_PREY)
    for (_ in range(120)) {
        if (figure_get_target_figure_id(beast) == 0) {
            for (id in fixed_array(ostrich, enemy, beast)) {
                test_figure_set_speed(id, 0)
            }
            test_pump_frames(1)
        }
    }
    check_equal(figure_get_target_figure_id(beast), enemy, "the prey of {raid.beast}, the ostrich is {ostrich}")

    city_remove_figures(int(raid.beast))
    test_figure_update_day(raid.start_raid(land + int2(2, 0), 1))
    check_equal(test_count_figures(raid.beast), 0, "{raid.beast} after the last day of the raid")
}
