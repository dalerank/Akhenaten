require tests/integral_test

// OG paint maker: cost 20/80/100/120/150, 12 workers, labor seeker below 51 houses, paintmaker_r.wav as ambient and info
// sound. It needs 100 henna all along, makes one point per worker a day up to 400, then a cart leaves with 100 paint and
// the henna is taken; no paint is stored. It animates while there is henna and some workers.

let WORKSHOP = BuildingType.paint_workshop
let COST = fixed_array(20, 80, 100, 120, 150)
let STAFF = 12
let HENNA = 100
let PAINT = 100
let DONE = 400
let INFO_SOUND = "Wavs/paintmaker_r.wav"

struct Workshop {
    id : int

    function make_day() {
        test_city_industry_update_production()
    }

    function animates() : bool {
        building_at(self.id).play_animation = true
        test_building_call(self.id, "update_animation")
        return building_at(self.id).play_animation
    }

    function check_state(progress, henna : int; animates : bool; what : string) {
        check_equal(building_industry_progress(self.id), progress, "progress {what}")
        check_equal(building_at(self.id).stored_resource(Resource.henna), henna, "henna {what}")
        check_equal(building_at(self.id).stored_resource(Resource.paint), 0, "paint {what}")
        check_equal(self.animates(), animates, "the animation {what}")
    }

    function check_cart() {
        test_building_spawn_figure(self.id)
        let cart = test_building_figure_id(self.id, int(BuildingSlot.cartpusher))
        if (check(cart != 0 && figure_is_valid(cart), "a cart leaves")) {
            check_equal(test_figure_resource(cart), int(Resource.paint), "the load of the cart")
            check_equal(test_figure_carrying_amount(cart), PAINT, "the amount on the cart")
        }
    }
}

function check_config(id : int) {
    let params & = unsafe(building_params(WORKSHOP))
    for (difficulty, cost in count(), COST) {
        check_equal(test_building_dcy(WORKSHOP, "cost", difficulty), cost, "cost at difficulty {difficulty}")
    }
    check_equal(params.price, COST[game_difficulty()], "the price")
    check_equal(int(params.min_houses_coverage), 50, "the houses for a labor seeker")
    check_equal(test_building_dcy(WORKSHOP, "laborers", 0), STAFF, "laborers")
    check_equal(building_at(id).size, 2, "the size")
    check_equal(building_get_static_params_property_string(int(WORKSHOP), "info_sound"), INFO_SOUND, "the info sound")
    check_equal(test_sound_city_mark_building(id, 4), test_sound_city_channel("paint_workshop"), "the ambient channel")
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(10000)
    var workshop = Workshop(id = test_building_place(WORKSHOP))
    check_building_placed(workshop.id, WORKSHOP)
    check_config(workshop.id)

    test_building_force_road_access(workshop.id)
    test_building_set_houses_covered(workshop.id, 100)
    test_building_set_workers(workshop.id, STAFF)
    test_building_update_day(workshop.id)
    workshop.make_day()
    workshop.check_state(0, 0, false, "without henna")

    building_at(workshop.id).consume_resource(Resource.henna, -HENNA)
    test_building_update_day(workshop.id)
    workshop.make_day()
    workshop.check_state(STAFF, HENNA, true, "after a day")

    for (_ in range(40)) {
        workshop.make_day()
        test_building_update_day(workshop.id)
    }
    workshop.check_state(DONE, HENNA, true, "when it is done")
    check_equal(building_industry_progress_pct(workshop.id), 100, "percent when it is done")

    workshop.check_cart()
    workshop.check_state(0, 0, false, "after the cart")
}
