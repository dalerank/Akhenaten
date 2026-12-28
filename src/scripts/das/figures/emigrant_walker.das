module emigrant_walker

require service_walker
require figure_data
require figure_config

enum Action {
    created = 0
    exiting = 1
    leaving = 2
    legacy_created = 8
    legacy_exiting = 9
    legacy_leaving = 10
}

struct Config {
    start_ticks : int = 4
    road_radius : int = 5
    exit_progress_on_tile : int = 15
}

struct EmigrantData {
    people : uint8
}

let settings = Config()

function advance_action(var f : Figure; action : Action) {
    f.advance_action(int(action))
}

[script_call]
function create_emigrant(house_id, people : int) {
    var house & = unsafe(get_building(house_id))
    if (!house.is_house) {
        return
    }
    remove_population(people)
    if (people < house.house_population) {
        house.change_population(-people)
    } else {
        house.change_to_vacant_lot()
    }
    var f = figure_create(FigureType.emigrant, house.tile, DIR_TOP_RIGHT)
    if (int(f.id) == 0) {
        return
    }
    f.advance_action(Action.created)
    f.wait_ticks = int16(0)
    var d = f.data(type<EmigrantData>)
    d.people = uint8(people)
}

[figure(type=emigrant)]
struct EmigrantWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.any
            can_cross_ferry = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 2; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 3; max_frames = 8; loop = false }
                Anim cart { pack = Pack.spr_main; id = 52; max_frames = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.emigrant) }
            }

            sounds {
                Sound emigrant_no_job_in_city { file = "emigrant_e01.wav"; text = "#emigrant_no_job_in_city" }
                Sound emigrant_no_food_in_city { file = "emigrant_e02.wav"; text = "#emigrant_no_food_in_city" }
                Sound emigrant_tax_too_high { file = "emigrant_e03.wav"; text = "#emigrant_tax_too_high" }
                Sound emigrant_salary_too_low { file = "emigrant_e04.wav"; text = "#emigrant_salary_too_low" }
                Sound emigrant_no_house_for_me { file = "emigrant_e05.wav"; text = "#emigrant_no_house_for_me" }
                Sound emigrant_disease_risk { file = "emigrant_disease_risk.wav"; text = "#emigrant_disease_risk" }
                Sound emigrant_city_have_no_army { file = "emigrant_city_have_no_army.wav"; text = "#emigrant_city_have_no_army" }
                Sound emigrant_need_workers { file = "emigrant_need_workers.wav"; text = "#emigrant_need_workers" }
                Sound emigrant_gods_are_angry { file = "emigrant_gods_are_angry.wav"; text = "#emigrant_gods_are_angry" }
                Sound emigrant_city_is_bad { file = "emigrant_city_is_bad.wav"; text = "#emigrant_city_is_bad" }
                Sound emigrant_low_entertainment { file = "emigrant_low_entertainment.wav"; text = "#emigrant_low_entertainment" }
                Sound emigrant_city_is_good { file = "emigrant_city_is_good.wav"; text = "#emigrant_city_is_good" }
                Sound emigrant_city_is_amazing { file = "emigrant_city_is_amazing.wav"; text = "#emigrant_city_is_amazing" }
            }
        }
    }

    function wait_in_house() {
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        f.set_animation_frame(0)
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) <= settings.start_ticks) {
            return
        }
        let road = closest_road(f.tile, 1, settings.road_radius)
        let way_out = road.valid ? road : city_entry_point()
        f.set_destination(way_out)
        f.roam_length = int16(0)
        f.use_cross_country = true
        f.set_cross_country_destination(way_out)
        f.advance_action(Action.exiting)
    }

    function walk_to_road() {
        f.use_cross_country = true
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        if (f.do_goto(f.destination, int(TerrainUsage.any), int(Action.leaving), -1)) {
            f.set_destination(city_entry_point())
            f.roam_length = int16(0)
            f.progress_on_tile = uint8(settings.exit_progress_on_tile)
        }
        f.set_flag(FIGURE_FLAG_INVISIBLE, int(f.in_building_wait_ticks) != 0)
    }

    function leave_city() {
        f.use_cross_country = false
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)
        f.set_destination(city_entry_point())
        f.move_ticks(int(f.speed_multiplier))
        let direction = int(f.direction)
        if (direction == DIR_NONE || direction == DIR_REROUTE || direction == DIR_CAN_NOT_REACH) {
            f.poof()
        }
    }

    function action() {
        f.terrain_usage = uint8(TerrainUsage.any)
        let state = int(f.action_state)
        if (state == int(Action.created) || state == int(Action.legacy_created)) {
            self.wait_in_house()
        } elif (state == int(Action.exiting) || state == int(Action.legacy_exiting)) {
            self.walk_to_road()
        } elif (state == int(Action.leaving) || state == int(Action.legacy_leaving)) {
            self.leave_city()
        } else {
            f.advance_action(Action.created)
        }
    }

    function roaming() {
    }

    function animation() {
        f.set_default_animation()
        let state = int(f.action_state)
        if (state == int(Action.leaving) || state == int(Action.legacy_leaving)) {
            f.pull_cart(f.first_image("cart"), f.image_direction)
        }
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(mood_is(LowMoodReason.many_tents) || int(f.destination_building_id) == 0, "emigrant_no_house_for_me")
        keys.add_if(city().health < 30, "emigrant_disease_risk")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "emigrant_no_job_in_city")
        keys.add_if(mood_is(LowMoodReason.no_food), "emigrant_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.high_taxes), "emigrant_tax_too_high")
        keys.add_if(mood_is(LowMoodReason.low_wages), "emigrant_salary_too_low")
        keys.add_if(no_army(), "emigrant_city_have_no_army")
        keys.add_if(need_workers(), "emigrant_need_workers")
        keys.add_if(gods_are_angry(), "emigrant_gods_are_angry")
        keys.add_if(low_reputation(), "emigrant_city_is_bad")
        keys.add_if(low_entertainment(), "emigrant_low_entertainment")
        if (sentiment > 90) {
            keys.push("emigrant_city_is_amazing")
        } elif (sentiment > 50) {
            keys.push("emigrant_city_is_good")
        }
        return keys.pick("emigrant_no_house_for_me")
    }
}
