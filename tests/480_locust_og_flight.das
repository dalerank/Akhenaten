require tests/integral_test

let LOCUST = FigureType.locust
let FARM = BuildingType.grain_farm
let SWARM = 9
let PLAGUE_TICKS = 2632
let FLY_OFF_TICKS = 1000
let ANYWHERE = 7

enum LocustAction {
    going_to_field = 121
    eating = 122
    flying_off = 123
}

function start_plague() {
    for (month in range(1, 13)) {
        if (test_plagues_locusts_countdown() != PLAGUE_TICKS) {
            test_plagues_set_locusts_countdown(-1)
            locusts_month(month)
        }
    }
    check_equal(test_plagues_locusts_countdown(), PLAGUE_TICKS, "the ticks of the plague")
}

function count_in(swarm : array<int>; action : LocustAction) : int {
    var locusts = 0
    for (id in swarm) {
        if (figure_is_valid(id) && figure_get_action_state(id) == int(action)) {
            locusts++
        }
    }
    return locusts
}

function run_until(swarm : array<int>; action : LocustAction; locusts, ticks : int) : bool {
    for (_ in range(ticks)) {
        if (count_in(swarm, action) >= locusts) {
            return true
        }
        test_run_ticks(1)
    }
    return count_in(swarm, action) >= locusts
}

function check_way(swarm : array<int>; farm : int) {
    check(run_until(swarm, LocustAction.going_to_field, 1, 400), "a locust sets out")
    test_run_ticks(3)
    for (id in swarm) {
        if (figure_get_action_state(id) == int(LocustAction.going_to_field)) {
            check(!figure_at(id).use_cross_country, "the locust {id} flies straight")
            check_equal(int(figure_at(id).terrain_usage), ANYWHERE, "where the locust {id} may go")
        }
    }
    save_and_load("test_locust_flight.svx")
    for (id in swarm) {
        check_equal(figure_get_type(id), int(LOCUST), "the locust {id} after loading")
        check_equal(test_locust_farm(id), farm, "the farm of the locust {id} after loading")
    }
}

function check_eats(swarm : array<int>; farm : int) {
    check(run_until(swarm, LocustAction.eating, length(swarm), 1200), "all the locusts eat")
    check_equal(figure_get_anim_key(swarm[0]), "eating", "the animation of an eating locust")
    let crop = building_farm_progress(farm)
    let ticks = test_plagues_locusts_countdown()
    check(crop <= ticks - FLY_OFF_TICKS, "the crop {crop} with {ticks} ticks of the plague left")
}

function check_flies_off(swarm : array<int>) {
    test_plagues_set_locusts_countdown(FLY_OFF_TICKS + 1)
    test_run_ticks(2)
    check_equal(count_in(swarm, LocustAction.flying_off), length(swarm), "locusts that fly off")
    var ticks = 0
    for (_ in range(1500)) {
        if (test_count_figures(LOCUST) != 0) {
            test_run_ticks(1)
            ticks++
        }
    }
    check_equal(test_count_figures(LOCUST), 0, "locusts after the plague")
    check(ticks >= 10, "the locusts fly {ticks} ticks")
}

[export]
function run_test() {
    test_reload_city_session()
    allow_building(FARM)
    test_set_treasury(500000)
    city_remove_figures(int(LOCUST))
    check_equal(figure_get_static_params_property_int(int(LOCUST), "max_damage"), 10, "the hit points of a locust")
    let farm = test_farm_place(FARM, TERRAIN_FLOODPLAIN)
    check_building_placed(farm, FARM)
    building_farm_set_progress(farm, 2000)
    start_plague()
    let swarm <- figures_of(LOCUST)
    check_equal(length(swarm), SWARM, "locusts for one farm")
    for (id in swarm) {
        check_equal(test_figure_current_height(id), 0, "the height of the locust {id}")
    }
    check_way(swarm, farm)
    check_eats(swarm, farm)
    check_flies_off(swarm)
}
