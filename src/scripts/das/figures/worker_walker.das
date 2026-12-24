module worker_walker

require service_walker
require figure_config

[figure(type=laborer)]
struct WorkerWalker : ServiceWalker {
    function config(var p : figure_worker_static_params) {
        with (p) {
            overlay = Overlay.labor
            animations.walk = Anim(pack = Pack.spr_main, id = 116, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 117, max_frames = 8, loop = false)
            animations.work = Anim(pack = Pack.spr_main, id = 118, max_frames = 12)
            animations.pulling = Anim(pack = Pack.spr_main, id = 160, max_frames = 12)
            sounds.worker_going_to_workplace = Sound(file = "worker_e02.wav", text = "#worker_going_to_workplace")
            sounds.worker_farm_is_flooded = Sound(file = "worker_e03.wav", text = "#worker_farm_is_flooded")
            sounds.worker_desease_can_start_at_any_moment = Sound(file = "worker_g01.wav", text = "#worker_desease_can_start_at_any_moment")
            sounds.worker_no_food_in_city = Sound(file = "worker_g02.wav", text = "#worker_no_food_in_city")
            sounds.worker_enemies_in_city = Sound(file = "worker_g03.wav", text = "#worker_enemies_in_city")
            sounds.worker_need_workers = Sound(file = "worker_g04.wav", text = "#worker_need_workers")
            sounds.worker_gods_are_angry = Sound(file = "worker_g05.wav", text = "#worker_gods_are_angry")
            sounds.worker_city_is_bad = Sound(file = "worker_g06.wav", text = "#worker_city_is_bad")
            sounds.worker_much_unemployments = Sound(file = "worker_g07.wav", text = "#worker_much_unemployments")
            sounds.worker_low_entertainment = Sound(file = "worker_g08.wav", text = "#worker_low_entertainment")
            sounds.worker_city_is_good = Sound(file = "worker_g09.wav", text = "#worker_city_is_good")
            sounds.worker_city_is_amazing = Sound(file = "worker_g10.wav", text = "#worker_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 10
            record_path = true
            can_cross_ferry = true
            boards_ferry = true
            load = uint16(400)
            yard_wait_ticks = uint16(4)
            ramp_route_retry_ticks = uint16(30)
            ramp_route_give_up_ticks = uint16(120)
            delivered_wait_ticks = uint16(42)
            ferry_wait_ticks = uint16(100)
            max_roam_ticks = uint16(512)
            farm_walk_ticks = uint16(3200)
            home_road_radius = uint8(2)
            max_out = uint8(4)
            labor_seeker_houses = uint8(50)
            spawn_delay_full = uint8(3)
            spawn_delay_75_percent = uint8(7)
            spawn_delay_50_percent = uint8(15)
            spawn_delay_25_percent = uint8(29)
            spawn_delay_low = uint8(47)
            farm_search_distance = uint8(40)
            farm_busy_labor_days = uint8(48)
            farm_labor_days = uint8(96)
            camp_labor_days = uint8(32)
            level_tiles_in_a_row = uint8(4)
            monument_work_searches = uint8(4)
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
