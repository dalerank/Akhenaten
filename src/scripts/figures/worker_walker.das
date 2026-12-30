module worker_walker

require service_walker
require figure_config

[figure(type=laborer)]
struct WorkerWalker : ServiceWalker {
    function config(var p : figure_worker_static_params) {
        p {
            overlay = Overlay.labor
            category = FigureCategory.citizen
            max_damage = 10
            record_path = true
            can_cross_ferry = true
            boards_ferry = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 116; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 117; max_frames = 8; loop = false }
                Anim work { pack = Pack.spr_main; id = 118; max_frames = 12 }
                Anim pulling { pack = Pack.spr_main; id = 160; max_frames = 12 }
            }

            sounds {
                Sound worker_going_to_workplace { file = "worker_e02.wav"; text = "#worker_going_to_workplace" }
                Sound worker_farm_is_flooded { file = "worker_e03.wav"; text = "#worker_farm_is_flooded" }
                Sound worker_desease_can_start_at_any_moment { file = "worker_g01.wav"; text = "#worker_desease_can_start_at_any_moment" }
                Sound worker_no_food_in_city { file = "worker_g02.wav"; text = "#worker_no_food_in_city" }
                Sound worker_enemies_in_city { file = "worker_g03.wav"; text = "#worker_enemies_in_city" }
                Sound worker_need_workers { file = "worker_g04.wav"; text = "#worker_need_workers" }
                Sound worker_gods_are_angry { file = "worker_g05.wav"; text = "#worker_gods_are_angry" }
                Sound worker_city_is_bad { file = "worker_g06.wav"; text = "#worker_city_is_bad" }
                Sound worker_much_unemployments { file = "worker_g07.wav"; text = "#worker_much_unemployments" }
                Sound worker_low_entertainment { file = "worker_g08.wav"; text = "#worker_low_entertainment" }
                Sound worker_city_is_good { file = "worker_g09.wav"; text = "#worker_city_is_good" }
                Sound worker_city_is_amazing { file = "worker_g10.wav"; text = "#worker_city_is_amazing" }
            }

            load = 400
            yard_wait_ticks = 4
            ramp_route_retry_ticks = 30
            ramp_route_give_up_ticks = 120
            delivered_wait_ticks = 42
            ferry_wait_ticks = 100
            max_roam_ticks = 512
            farm_walk_ticks = 3200
            home_road_radius = 2
            max_out = 4
            labor_seeker_houses = 50
            spawn_delay_full = 3
            spawn_delay_75_percent = 7
            spawn_delay_50_percent = 15
            spawn_delay_25_percent = 29
            spawn_delay_low = 47
            farm_search_distance = 40
            farm_busy_labor_days = 48
            farm_labor_days = 96
            camp_labor_days = 32
            level_tiles_in_a_row = 4
            monument_work_searches = 4
        }
    }

    function phrase_key() : string {
        if (city().invading_enemies > 10) {
            return "worker_enemies_in_city"
        }
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(int(f.action_state) == int(LaborerAction.to_farm), "worker_going_to_workplace")
        keys.add_if(!city().floods_farmable, "worker_farm_is_flooded")
        keys.add_if(city().health < 30, "worker_desease_can_start_at_any_moment")
        keys.add_if(need_workers(), "worker_need_workers")
        keys.add_if(mood_is(LowMoodReason.no_food), "worker_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "worker_much_unemployments")
        keys.add_if(gods_are_angry(), "worker_gods_are_angry")
        keys.add_if(low_reputation(), "worker_city_is_bad")
        keys.add_if(low_entertainment(), "worker_low_entertainment")
        if (sentiment > 90) {
            keys.push("worker_city_is_amazing")
        } elif (sentiment > 50) {
            keys.push("worker_city_is_good")
        }
        return keys.pick("worker_going_to_workplace")
    }
}
