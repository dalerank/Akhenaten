module magistrate_walker

require service_walker
require figure_config
require figure_data

struct Config {
    home_road_radius : int = 2
    crime_reduction : int = 500
    walk_frames : int = 12
}

let settings = Config()

struct MagistrateData {
    wait_ticks_next_target : uint8
    walk_frame : uint8
}

function is_action(f : Figure; action : LawWalkerAction) : bool {
    return int(f.action_state) == int(action)
}

function advance_action(var f : Figure; action : LawWalkerAction) {
    f.advance_action(int(action))
}

[figure(type=magistrate)]
struct MagistrateWalker : HomeWalker {
    d : MagistrateData?

    function config(var p : figure_static_params) {
        with (p) {
            overlay = Overlay.couthouse
            animations.walk = Anim(pack = Pack.spr_main, id = 212, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 213, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.spr_main, id = 212, max_frames = 6)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.magistrate))
            sounds.magistrate_i_hope_we_are_ready = Sound(file = "magistrate_e02.wav", text = "#magistrate_i_hope_we_are_ready")
            sounds.magistrate_no_criminals_in_city = Sound(file = "magistrate_e03.wav", text = "#magistrate_no_criminals_in_city")
            sounds.magistrate_all_good_in_city = Sound(file = "magistrate_e04.wav", text = "#magistrate_all_good_in_city")
            sounds.magistrate_streets_still_arent_safety = Sound(file = "magistrate_e05.wav", text = "#magistrate_streets_still_arent_safety")
            sounds.magistrate_disease_in_city = Sound(file = "magistrate_g01.wav", text = "#magistrate_disease_in_city")
            sounds.magistrate_no_food_in_city = Sound(file = "magistrate_g02.wav", text = "#magistrate_no_food_in_city")
            sounds.magistrate_city_not_safety = Sound(file = "magistrate_g03.wav", text = "#magistrate_city_not_safety")
            sounds.magistrate_need_workers = Sound(file = "magistrate_g04.wav", text = "#magistrate_need_workers")
            sounds.magistrate_gods_are_angry = Sound(file = "magistrate_g05.wav", text = "#magistrate_gods_are_angry")
            sounds.magistrate_city_bad_reputation = Sound(file = "magistrate_g06.wav", text = "#magistrate_city_bad_reputation")
            sounds.magistrate_much_unemployments = Sound(file = "magistrate_g07.wav", text = "#magistrate_much_unemployments")
            sounds.magistrate_no_entertainment_need = Sound(file = "magistrate_g08.wav", text = "#magistrate_no_entertainment_need")
            sounds.magistrate_city_not_bad = Sound(file = "magistrate_g09.wav", text = "#magistrate_city_not_bad")
            sounds.magistrate_city_is_amazing = Sound(file = "magistrate_g10.wav", text = "#magistrate_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 10
            attack_value = 0
            defense_value = 0
            meta.text_id = 210
            meta.help_link = "message_history_defensive_structures"
            terrain_usage = TerrainUsage.roads
            max_roam_length = 640
        }
    }

    function acquire_attack() {
        f.set_flag(FIGURE_FLAG_IN_ATTACK, true)
    }

    function home_road() : Tile {
        return f.home.closest_road(settings.home_road_radius)
    }

    function leave_home() {
        d.walk_frame = uint8(0)
        f.wait_ticks = int16(int(f.wait_ticks) - 1)
        if (int(f.wait_ticks) > 0) {
            return
        }
        if (!self.home_road().valid) {
            f.poof()
            return
        }
        f.advance_action(LawWalkerAction.roaming)
        f.roam_length = int16(0)
    }

    function return_home() {
        let road = self.home_road()
        if (!road.valid) {
            f.poof()
            return
        }
        f.advance_action(LawWalkerAction.returning)
        f.set_destination(road)
        f.route_remove()
    }

    function walk_home() {
        f.move_ticks(int(f.speed_multiplier))
        let direction = int(f.direction)
        if (direction == DIR_REROUTE || direction == DIR_CAN_NOT_REACH) {
            f.poof()
        } elif (direction == DIR_NONE) {
            f.advance_action(LawWalkerAction.entering_exiting)
            f.set_destination(f.home.tile)
            f.roam_length = int16(0)
        }
    }

    function action() {
        f.terrain_usage = uint8(TerrainUsage.roads)
        let frame = int(d.walk_frame) + 1
        d.walk_frame = uint8(frame >= settings.walk_frames ? 0 : frame)

        if (f.in_attack) {
            f.fight()
            return
        }

        if (f.is_action(LawWalkerAction.roaming)) {
            f.roam_length = int16(int(f.roam_length) + 1)
            if (int(f.roam_length) >= int(f.max_roam_length)) {
                self.return_home()
            }
            f.roam_ticks(int(f.speed_multiplier))
        } elif (f.is_action(LawWalkerAction.returning)) {
            self.walk_home()
        } elif (f.is_action(LawWalkerAction.entering_exiting)) {
            f.enter_home()
        } elif (f.is_action(LawWalkerAction.created)) {
            self.leave_home()
        } elif (int(f.action_state) != ACTION_CORPSE) {
            f.advance_action(LawWalkerAction.created)
        }
    }

    function animation() {
        f.set_default_animation()
        if (int(f.action_state) == ACTION_CORPSE) {
            f.set_animation("death")
        } else {
            f.set_animation(f.in_attack ? "attack" : "walk")
        }
    }

    function provide_service() : int {
        let crime_seen = f.reduce_crime(settings.crime_reduction)
        f.cover_inhabited_houses(HouseCoverage.magistrate)
        f.min_max_seen = uint8(crime_seen)
        return 0
    }

    function phrase_key() : string {
        if (city().health < 40) {
            return "magistrate_disease_in_city"
        }
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(city().criminals <= 0, "magistrate_no_criminals_in_city")
        keys.add_if(mood_is(LowMoodReason.no_food), "magistrate_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "magistrate_much_unemployments")
        keys.add_if(no_army(), "magistrate_city_not_safety")
        keys.add_if(need_workers(), "magistrate_need_workers")
        keys.add_if(gods_are_angry(), "magistrate_gods_are_angry")
        keys.add_if(city().kingdom_rating < 10, "magistrate_city_bad_reputation")
        keys.add_if(city().houses_missing_more_entertainment > 0, "magistrate_no_entertainment_need")
        if (sentiment > 90) {
            keys.push("magistrate_city_is_amazing")
        } elif (sentiment > 30) {
            keys.push("magistrate_city_not_bad")
        }
        if (int(f.min_max_seen) > 60) {
            keys.push("magistrate_all_good_in_city")
        } else {
            keys.push("magistrate_streets_still_arent_safety")
        }
        keys.push("magistrate_i_hope_we_are_ready")
        return keys.pick("")
    }
}
