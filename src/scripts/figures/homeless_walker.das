module homeless_walker

require service_walker
require figure_data
require figure_config

enum Action {
    created = 0
    going_to_house = 1
    entering_house = 2
    leaving = 3
    legacy_created = 8
    legacy_going_to_house = 9
    legacy_entering_house = 10
    legacy_leaving = 11
    wandering = 16
}

struct Config {
    look_ticks : int = 51
    leaving_look_ticks : int = 30
    lost_wait_ticks : int = 20
    road_radius : int = 2
    search_distance : int = 1000
    max_reroutes : int = 20
    wander_step : int = 2
    wander_bias : int = 4
    wander_distance : int = 8
}

struct HomelessData {
    house_id : uint16
    people : uint8
}

let settings = Config()

function advance_action(var f : Figure; action : Action) {
    f.advance_action(int(action))
}

[script_call]
function create_homeless(at : int2; people : int) {
    remove_homeless(people)
    var f = figure_create(FigureType.homeless, Tile(at.x, at.y), DIR_TOP_RIGHT)
    if (int(f.id) == 0) {
        return
    }
    f.advance_action(Action.created)
    f.wait_ticks = int16(0)
    var d = f.data(type<HomelessData>)
    d.people = uint8(people)
}

[figure(type=homeless)]
struct HomelessWalker : ServiceWalker {
    d : HomelessData?

    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.prefer_roads
            can_cross_ferry = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 12; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 13; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.homeless) }
            }

            sounds {
                Sound homeless_no_job_in_city { file = "homeless_no_job_in_city.wav"; text = "#homeless_no_job_in_city" }
                Sound homeless_no_food_in_city { file = "homeless_no_food_in_city.wav"; text = "#homeless_no_food_in_city" }
                Sound homeless_tax_too_high { file = "homeless_tax_too_high.wav"; text = "#homeless_tax_too_high" }
                Sound homeless_salary_too_low { file = "homeless_salary_too_low.wav"; text = "#homeless_salary_too_low" }
                Sound homeless_found_new_house { file = "homeless_found_new_house.wav"; text = "#homeless_found_new_house" }
                Sound homeless_no_house_for_me { file = "homeless_no_house_for_me.wav"; text = "#homeless_no_house_for_me" }
                Sound homeless_need_workers { file = "homeless_need_workers.wav"; text = "#homeless_need_workers" }
                Sound homeless_city_is_bad { file = "homeless_city_is_bad.wav"; text = "#homeless_city_is_bad" }
                Sound homeless_gods_are_angry { file = "homeless_gods_are_angry.wav"; text = "#homeless_gods_are_angry" }
                Sound homeless_i_cant_find_a_place_to_live { file = "vagrant_e02.wav"; text = "#homeless_i_cant_find_a_place_to_live" }
                Sound homeless_city_bad_reputation { file = "homeless_city_bad_reputation.wav"; text = "#homeless_city_bad_reputation" }
                Sound homeless_city_is_good { file = "homeless_city_is_good.wav"; text = "#homeless_city_is_good" }
                Sound homeless_i_was_kicked_out_of_my_home { file = "vagrant_e01.wav"; text = "#homeless_i_was_kicked_out_of_my_home" }
            }
        }
    }

    function destroy() {
        let id = int(d.house_id) != 0 ? int(d.house_id) : int(f.home_building_id)
        if (id != 0) {
            var house & = unsafe(get_building(id))
            house.forget_figure(*f)
        }
    }

    function closest_house_with_room() : int {
        var found = 0
        var closest = settings.search_distance
        each_house($(var house : Building) {
            if (house.has_figure(BuildingSlot.immigrant)) {
                return
            }
            if (house.is_lived_in && int(house.distance_from_entry) > 0 && house.house_room > 0) {
                let distance = f.tile.distance_to(house.tile)
                if (distance < closest) {
                    closest = distance
                    found = int(house.id)
                }
            }
        })
        return found
    }

    function go_to_house(house_id : int) : bool {
        var house & = unsafe(get_building(house_id))
        let road = house.closest_road(settings.road_radius)
        if (!road.valid) {
            return false
        }
        house.fill_slot(BuildingSlot.immigrant, *f)
        d.house_id = uint16(house_id)
        f.home_building_id = uint16(house_id)
        f.set_destination(road)
        f.roam_length = int16(0)
        f.advance_action(Action.going_to_house)
        return true
    }

    function look_for_house() {
        f.set_animation_frame(0)
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) <= settings.look_ticks) {
            return
        }
        let house_id = self.closest_house_with_room()
        if (house_id == 0) {
            f.set_destination(city_exit_point())
            f.roam_length = int16(0)
            f.wait_ticks = int16(0)
            f.advance_action(Action.leaving)
        } elif (!self.go_to_house(house_id)) {
            f.poof()
        }
    }

    function walk_to_house() {
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)
        f.move_ticks(int(f.speed_multiplier))
        var house & = unsafe(get_building(int(d.house_id)))
        let direction = int(f.direction)
        if (direction == DIR_REROUTE || direction == DIR_CAN_NOT_REACH) {
            house.forget_figure(*f)
            f.poof()
        } elif (direction == DIR_NONE) {
            if (int(house.id) == 0) {
                f.poof()
                return
            }
            f.set_destination(house.tile)
            f.use_cross_country = true
            f.set_cross_country_destination(house.tile)
            f.roam_length = int16(0)
            f.advance_action(Action.entering_house)
        }
    }

    function enter_house() {
        f.use_cross_country = true
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
        if (!f.move_cross_country(1)) {
            return
        }
        var house & = unsafe(get_building(int(d.house_id)))
        if (house.house_room > 0) {
            house.add_population(int(d.people), true)
        } else {
            house.forget_figure(*f)
        }
        f.poof()
    }

    function has_given_up() : bool {
        f.routing_try_reroute_counter = uint8(int(f.routing_try_reroute_counter) + 1)
        if (int(f.routing_try_reroute_counter) > settings.max_reroutes) {
            f.poof()
            return true
        }
        return false
    }

    function wander() {
        f.roam_wander_freely = false
        f.do_goto(f.destination, int(TerrainUsage.any), int(Action.leaving), int(Action.leaving))
        let direction = int(f.direction)
        if (direction != DIR_CAN_NOT_REACH && direction != DIR_REROUTE || self.has_given_up()) {
            return
        }
        f.revive()
        f.set_destination(random_around_point(f.tile, f.tile, settings.wander_step, settings.wander_bias,
            settings.wander_distance))
        f.direction = uint8(DIR_TOP_RIGHT)
        f.advance_action(Action.leaving)
    }

    function lose_the_way() {
        f.wait_ticks = int16(settings.lost_wait_ticks)
        f.route_remove()
        f.revive()
        f.set_destination(closest_exit_tile())
        f.direction = uint8(DIR_TOP_RIGHT)
        f.advance_action(Action.wandering)
    }

    function leave_city() {
        f.set_destination(city_exit_point())
        f.move_ticks(int(f.speed_multiplier))
        let direction = int(f.direction)
        if (direction == DIR_NONE) {
            f.poof()
            return
        }
        if (direction == DIR_CAN_NOT_REACH) {
            if (!self.has_given_up()) {
                self.lose_the_way()
            }
            return
        }
        if (direction == DIR_REROUTE) {
            f.route_remove()
        }
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) > settings.leaving_look_ticks) {
            f.wait_ticks = int16(0)
            let house_id = self.closest_house_with_room()
            if (house_id > 0 && self.go_to_house(house_id)) {
                f.route_remove()
            }
        }
    }

    function action() {
        f.terrain_usage = uint8(TerrainUsage.prefer_roads)
        let state = int(f.action_state)
        if (state == int(Action.created) || state == int(Action.legacy_created)) {
            self.look_for_house()
        } elif (state == int(Action.going_to_house) || state == int(Action.legacy_going_to_house)) {
            self.walk_to_house()
        } elif (state == int(Action.wandering)) {
            self.wander()
        } elif (state == int(Action.leaving) || state == int(Action.legacy_leaving)) {
            self.leave_city()
        } elif (state == int(Action.entering_house) || state == int(Action.legacy_entering_house)) {
            self.enter_house()
        } else {
            f.advance_action(Action.created)
        }
    }

    function roaming() {
    }

    function phrase_key() : string {
        if (mood_is(LowMoodReason.no_jobs)) {
            return "homeless_no_job_in_city"
        }
        if (mood_is(LowMoodReason.no_food)) {
            return "homeless_no_food_in_city"
        }
        if (mood_is(LowMoodReason.high_taxes)) {
            return "homeless_tax_too_high"
        }
        if (mood_is(LowMoodReason.low_wages)) {
            return "homeless_salary_too_low"
        }
        var keys : array<string>
        let state = int(f.action_state)
        let sentiment = city().sentiment
        keys.add_if(state == int(Action.going_to_house) || state == int(Action.legacy_going_to_house), "homeless_found_new_house")
        keys.add_if(state == int(Action.leaving) || state == int(Action.legacy_leaving), "homeless_no_house_for_me")
        keys.add_if(need_workers(), "homeless_need_workers")
        keys.add_if(low_reputation(), "homeless_city_is_bad")
        keys.add_if(gods_are_angry(), "homeless_gods_are_angry")
        if (sentiment < 30) {
            keys.push("homeless_city_bad_reputation")
        } elif (sentiment > 50) {
            keys.push("homeless_city_is_good")
        }
        keys.push("homeless_i_was_kicked_out_of_my_home")
        keys.push("homeless_i_cant_find_a_place_to_live")
        return keys.pick("")
    }
}
