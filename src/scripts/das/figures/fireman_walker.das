module fireman_walker

require service_walker
require figure_config
require figure_data public
require walker_actions

struct FiremanData {
    extinguish_ticks : int16
}

struct Config {
    fire_detection_distance : int = 25
    look_ticks : int = 20
    ticks_at_fire : int = 50
    lost_ticks : int = 10
    risk_reduction_percent : int = 100
    og_risk_reduction : int = 100
}

let settings = Config()

[figure(type=fireman)]
struct FiremanWalker : HomeWalker {
    d : FiremanData?

    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.fire
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.animal
            max_roam_length = 640
            permission = Permission.maintenance
            record_path = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 6; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 7; max_frames = 8; loop = false }
                Anim fight_fire { pack = Pack.spr_main; id = 8; max_frames = 36 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.fireman) }
            }

            sounds {
                Sound fireman_fighting_fire { file = "fireman_e01.wav"; text = "#fireman_fighting_fire" }
                Sound fireman_going_to_fire { file = "fireman_e02.wav"; text = "#fireman_going_to_fire" }
                Sound fireman_fighting_fire_also { file = "fireman_e03.wav"; text = "#fireman_fighting_fire_also" }
                Sound fireman_desease_can_start_at_any_moment { file = "fireman_g01.wav"; text = "#fireman_desease_can_start_at_any_moment" }
                Sound fireman_no_food_in_city { file = "fireman_g02.wav"; text = "#fireman_no_food_in_city" }
                Sound fireman_city_not_safety_workers_leaving { file = "fireman_g03.wav"; text = "#fireman_city_not_safety_workers_leaving" }
                Sound fireman_need_workers { file = "fireman_g04.wav"; text = "#fireman_need_workers" }
                Sound fireman_gods_are_angry { file = "fireman_g05.wav"; text = "#fireman_gods_are_angry" }
                Sound fireman_hight_fire_level { file = "fireman_g06.wav"; text = "#fireman_hight_fire_level" }
                Sound fireman_need_more_workers { file = "fireman_g07.wav"; text = "#fireman_need_more_workers" }
                Sound fireman_low_entertainment { file = "fireman_g08.wav"; text = "#fireman_low_entertainment" }
                Sound fireman_gods_are_pleasures { file = "fireman_g09.wav"; text = "#fireman_gods_are_pleasures" }
                Sound fireman_city_is_amazing { file = "fireman_g10.wav"; text = "#fireman_city_is_amazing" }
            }
        }
    }

    function is_looking_for_fire() : bool {
        let state = int(f.action_state)
        return (state != ACTION_CORPSE && state != int(FiremanAction.created)
            && state != int(FiremanAction.entering_exiting) && state != int(FiremanAction.going_to_fire)
            && state != int(FiremanAction.at_fire))
    }

    function look_for_fire() : bool {
        if (burning_ruins() == 0 || !self.is_looking_for_fire()) {
            return false
        }
        f.wait_ticks_missile = uint8(int(f.wait_ticks_missile) + 1)
        if (int(f.wait_ticks_missile) < settings.look_ticks) {
            return false
        }
        var ruin = f.head_to_closest_fire(settings.fire_detection_distance)
        if (ruin == null) {
            return false
        }
        f.wait_ticks_missile = uint8(0)
        f.advance_action(int(FiremanAction.going_to_fire))
        ruin.set_slot_figure(BuildingSlot.claim, *f)
        return true
    }

    function give_up_fire(var ruin : Building) {
        if (ruin.building_type == BuildingType.burning_ruin) {
            ruin.clear_slot(BuildingSlot.claim)
        }
    }

    function find_way_around() {
        f.movement_ticks_watchdog = uint8(int(f.movement_ticks_watchdog) + 1)
        var target = f.target_building
        var ahead = f.tile.neighbour(f.tile.direction_to(f.destination)).building
        if (ahead != null && ahead.building_type == BuildingType.burning_ruin) {
            self.give_up_fire(*target)
            f.set_destination_building(int(ahead.id))
            f.advance_action(int(FiremanAction.at_fire))
            d.extinguish_ticks = int16(0)
        }
        if (target.building_type != BuildingType.burning_ruin || target.state == BuildingState.unused) {
            self.give_up_fire(*target)
            f.advance_action(int(FiremanAction.returning))
        }
        if (int(f.movement_ticks_watchdog) > settings.lost_ticks) {
            f.movement_ticks_watchdog = uint8(0)
            self.give_up_fire(*target)
            f.route_remove()
            f.advance_action(int(FiremanAction.returning))
        }
    }

    function go_to_fire() {
        if (f.do_goto(f.destination, int(TerrainUsage.prefer_roads), int(FiremanAction.at_fire), -1)) {
            f.wait_ticks = int16(settings.ticks_at_fire)
            d.extinguish_ticks = int16(0)
        }
        if (int(f.direction) == DIR_REROUTE) {
            self.find_way_around()
        }
    }

    function fight_fire() {
        var ruin = f.target_building
        if (ruin.building_type == BuildingType.burning_ruin && ruin.placed && f.tile.distance_to(ruin.tile) < 2) {
            ruin.fire_duration = int16(1)
            fire_splash()
        } else {
            f.wait_ticks = int16(1)
        }
        f.attack_direction = uint8(f.tile.direction_to(ruin.tile) % 8)
        f.wait_ticks = int16(int(f.wait_ticks) - 1)
        if (int(f.wait_ticks) > 0 || int(d.extinguish_ticks) < f.animation_frames("fight_fire")) {
            d.extinguish_ticks = int16(int(d.extinguish_ticks) + 1)
            return
        }
        f.wait_ticks_missile = uint8(settings.look_ticks)
        f.advance_action(int(FiremanAction.returning))
        if (!game_feature("gameplay_change_fireman_returning") && !self.look_for_fire()) {
            f.poof()
        }
    }

    function action() {
        self.look_for_fire()
        let state = int(f.action_state)
        if (state == int(FiremanAction.created)) {
            f.advance_action(int(FiremanAction.roaming))
        } elif (state == int(FiremanAction.entering_exiting)) {
            f.enter_home()
        } elif (state == int(FiremanAction.roaming)) {
            f.roam(TerrainUsage.roads, int(FiremanAction.returning))
        } elif (state == int(FiremanAction.returning)) {
            if (f.return_home(TerrainUsage.prefer_roads, -1)) {
                f.hand_path_to_home()
            }
        } elif (state == int(FiremanAction.going_to_fire)) {
            self.go_to_fire()
        } elif (state == int(FiremanAction.at_fire)) {
            self.fight_fire()
        } elif (state == int(FiremanAction.going_to_enemy)) {
            f.advance_action(int(FiremanAction.returning))
        }
    }

    function animation() {
        f.set_default_animation()
        let state = int(f.action_state)
        if (state == int(FiremanAction.at_fire)) {
            f.direction = f.attack_direction
            f.set_animation("fight_fire")
        } elif (state == int(FiremanAction.roaming) || state == int(FiremanAction.returning)
                || state == int(FiremanAction.going_to_fire)) {
            f.set_animation("walk")
        }
    }

    function provide_service() : int {
        let original = game_feature("gameplay_og_fireman")
        var firehouse = f.home
        var seen = 0
        let served = f.each_building_near($(var part : Building) {
            var b = part.main
            let risk = int(b.fire_risk)
            let reduction = original ? settings.og_risk_reduction : risk * settings.risk_reduction_percent / 100
            b.fire_risk = uint16(max(risk - reduction, 0))
            if (original) {
                seen += b.house_population > 0 ? 1 : 0
            } else {
                seen = max(seen, b.house_happiness)
                firehouse.buildings_served_this_month = uint16(int(firehouse.buildings_served_this_month) + 1)
            }
        })
        f.min_max_seen = uint8(seen)
        return served
    }

    function phrase_key() : string {
        var keys : array<string>
        let state = int(f.action_state)
        if (state == int(FiremanAction.going_to_fire)) {
            return "fireman_going_to_fire"
        } elif (state == int(FiremanAction.at_fire)) {
            keys.push("fireman_fighting_fire")
            keys.push("fireman_fighting_fire_also")
            return keys.pick("")
        }
        keys.add_if(city().health < 20, "fireman_desease_can_start_at_any_moment")
        keys.add_if(mood_is(LowMoodReason.no_food), "fireman_no_food_in_city")
        keys.add_if(no_army(), "fireman_city_not_safety_workers_leaving")
        keys.add_if(need_workers(), "fireman_need_workers")
        keys.add_if(need_many_workers(), "fireman_need_more_workers")
        keys.add_if(city().high_fire_risk, "fireman_hight_fire_level")
        keys.push(gods_are_angry() ? "fireman_gods_are_angry" : "fireman_gods_are_pleasures")
        keys.add_if(low_entertainment(), "fireman_low_entertainment")
        keys.add_if(city().sentiment > 90, "fireman_city_is_amazing")
        return keys.pick("")
    }
}
