module architect_walker

require building_walker
require figure_config
require walker_actions

struct DamageLevels {
    extreme : int = 70
    high : int = 50
}

let damage_levels = DamageLevels()

struct Config {
    repair_radius : int = 2
    repair_percent : int = 100
    og_repair_amount : int = 100
    seen_damage_step : int = 10
    seek_ticks : int = 20
    seek_damage : int = 50
}

let settings = Config()

let COVERED_FROM = 155

[figure(type=architect)]
struct ArchitectWalker : BuildingWalker {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.damage
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.roads
            max_roam_length = 640
            permission = Permission.maintenance
            record_path = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 4; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 5; max_frames = 8; loop = false }
                Anim work_ground { pack = Pack.spr_main; id = 49; max_frames = 6 }
                Anim work_stand { pack = Pack.spr_main; id = 50; max_frames = 6 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.architect) }
            }

            sounds {
                Sound engineer_extreme_damage_level { file = "engineer_e01.wav"; text = "#engineer_extreme_damage_level" }
                Sound engineer_i_am_works { file = "engineer_e02.wav"; text = "#engineer_i_am_works" }
                Sound engineer_high_damage_level { file = "engineer_e01.wav"; text = "#engineer_high_damage_level" }
                Sound engineer_desease_can_start_at_any_moment { file = "engineer_g01.wav"; text = "#engineer_desease_can_start_at_any_moment" }
                Sound engineer_no_food_in_city { file = "engineer_g02.wav"; text = "#engineer_no_food_in_city" }
                Sound engineer_city_not_safety { file = "engineer_g03.wav"; text = "#engineer_city_not_safety" }
                Sound engineer_need_more_workers { file = "engineer_g04.wav"; text = "#engineer_need_more_workers" }
                Sound engineer_gods_are_angry { file = "engineer_g05.wav"; text = "#engineer_gods_are_angry" }
                Sound engineer_city_has_bad_reputation { file = "engineer_g06.wav"; text = "#engineer_city_has_bad_reputation" }
                Sound engineer_much_unemployments { file = "engineer_g07.wav"; text = "#engineer_much_unemployments" }
                Sound engineer_city_is_good { file = "engineer_g09.wav"; text = "#engineer_city_is_good" }
                Sound engineer_low_entertainment { file = "engineer_g08.wav"; text = "#engineer_low_entertainment" }
                Sound engineer_city_is_bad { file = "engineer_g09.wav"; text = "#engineer_city_is_bad" }
                Sound engineer_city_is_amazing { file = "engineer_g10.wav"; text = "#engineer_city_is_amazing" }
            }
        }
    }

    function is_original() : bool {
        return game_feature.gameplay_og_architect
    }

    function release_target(var target : Building) {
        let claimer = target.slot_figure(BuildingSlot.claim)
        if (claimer != null && claimer.id == f.id) {
            target.clear_slot(BuildingSlot.claim)
        }
    }

    function before_action() {
        if (!f.lives_at_home) {
            self.release_target(*f.target_building)
            f.poof()
        }
    }

    function can_repair(b : Building) : bool {
        if (!b.is_main || b.damage_proof || int(b.collapse_risk) <= settings.seek_damage || !b.touches_road
            || int(b.distance_from_entry) <= 0 || b.road_network_id != f.home.road_network_id) {
            return false
        }
        let claimer = b.slot_figure(BuildingSlot.claim)
        return claimer == null || claimer.figure_type != FigureType.architect || claimer.id == f.id
    }

    function most_damaged_building() : Building? {
        var worst_risk = settings.seek_damage
        var shortest = 0
        var found : Building?
        each_building($(var b : Building) {
            if (self.can_repair(b)) {
                let risk = int(b.collapse_risk)
                let distance = f.tile.distance_to(b.tile)
                if (risk > worst_risk || (risk == worst_risk && distance < shortest)) {
                    worst_risk = risk
                    shortest = distance
                    unsafe {
                        found = addr(b)
                    }
                }
            }
        })
        return found
    }

    function seek_damaged_building() {
        let state = int(f.action_state)
        if (state != int(ArchitectAction.roaming) && state != int(ArchitectAction.returning)) {
            return
        }
        f.wait_ticks_missile = uint8(int(f.wait_ticks_missile) + 1)
        if (int(f.wait_ticks_missile) < settings.seek_ticks) {
            return
        }
        var target = self.most_damaged_building()
        if (target == null) {
            return
        }
        f.wait_ticks_missile = uint8(0)
        f.advance_action(int(ArchitectAction.going_to_damage))
        f.set_destination_building(int(target.id))
        f.route_remove()
        if (!target.has_figure(BuildingSlot.claim)) {
            target.fill_slot(BuildingSlot.claim, *f)
        }
    }

    function go_to_damage() {
        let returning = int(ArchitectAction.returning)
        var target = f.target_building
        if (!target.valid || target.damage_proof || int(target.collapse_risk) <= settings.seek_damage) {
            self.release_target(*target)
            f.advance_action(returning)
            return
        }
        let arrived = f.walk_to_building(*target, returning, returning)
        if (arrived || int(f.action_state) != int(ArchitectAction.going_to_damage)) {
            self.release_target(*target)
        }
    }

    function leave_post() {
        if (!self.is_original()) {
            f.advance_action(int(ArchitectAction.roaming))
        } elif (!self.waits_inside()) {
            if (f.home.has_road_access) {
                self.cross_country_to(f.home.road_access, int(ArchitectAction.entering_exiting))
            } else {
                f.poof()
            }
        }
    }

    function return_to_post() {
        let entering = int(ArchitectAction.entering_exiting)
        if (self.is_original()) {
            self.walk_to_door(entering)
        } elif (f.return_home(TerrainUsage.roads, entering)) {
            f.hand_path_to_home()
        }
    }

    function action() {
        if (game_feature.gameplay_change_architect_patrol_most_damaged) {
            self.seek_damaged_building()
        }
        let state = int(f.action_state)
        if (state == int(ArchitectAction.created)) {
            self.leave_post()
        } elif (state == int(ArchitectAction.entering_exiting) || state == int(ArchitectAction.entering_exiting_old)) {
            if (self.is_original()) {
                self.cross_door(int(ArchitectAction.roaming))
            } else {
                f.enter_home()
            }
        } elif (state == int(ArchitectAction.roaming)) {
            if (self.is_original()) {
                f.set_flag(FIGURE_FLAG_INVISIBLE, false)
            }
            f.roam(TerrainUsage.roads, int(ArchitectAction.returning))
        } elif (state == int(ArchitectAction.returning)) {
            self.return_to_post()
        } elif (state == int(ArchitectAction.going_to_damage)) {
            self.go_to_damage()
        } elif (state != ACTION_CORPSE) {
            if (self.is_original()) {
                f.wait_ticks = int16(0)
                f.advance_action(int(ArchitectAction.created))
            } else {
                f.advance_action(int(ArchitectAction.returning))
            }
        }
    }

    function repair_walls() : int {
        var worst_damage = 0
        let radius = settings.repair_radius
        for (y in range(-radius, radius + 1)) {
            for (x in range(-radius, radius + 1)) {
                let tile = f.tile + int2(x, y)
                if ((tile.terrain() & TERRAIN_WALL) != 0 && tile.building_id() == 0) {
                    worst_damage = max(worst_damage, tile.damage)
                    tile.set_damage(max(tile.damage - settings.og_repair_amount, 0))
                }
            }
        }
        return worst_damage
    }

    function provide_service() : int {
        let original = self.is_original()
        var houses = 0
        var worst_damage = original ? self.repair_walls() : 0
        f.tile.architect_visit(settings.repair_radius)
        let served = f.each_building_near($(var part : Building) {
            var b = part.main
            let risk = int(b.collapse_risk)
            let repaired = original ? settings.og_repair_amount : risk * settings.repair_percent / 100
            worst_damage = max(worst_damage, risk)
            b.collapse_risk = uint16(max(risk - repaired, 0))
            if (b.house_population > 0) {
                houses++
            }
        })
        let seen = int(f.min_max_seen)
        f.min_max_seen = uint8(worst_damage > seen ? worst_damage : max(seen - settings.seen_damage_step, 0))
        return original ? houses : served
    }

    function any_collapse_risk_above(level : int) : bool {
        for (id in range(1, MAX_BUILDINGS)) {
            let b = building_at(id)
            if (b != null && int(b.collapse_risk) > level) {
                return true
            }
        }
        return false
    }

    function phrase_key() : string {
        if (int(f.action_state) == int(ArchitectAction.going_to_damage)) {
            return "engineer_extreme_damage_level"
        }
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(self.any_collapse_risk_above(damage_levels.extreme), "engineer_extreme_damage_level")
        keys.add_if(no_army(), "engineer_city_not_safety")
        keys.add_if(self.any_collapse_risk_above(damage_levels.high), "engineer_high_damage_level")
        keys.add_if(mood_is(LowMoodReason.no_food), "engineer_no_food_in_city")
        keys.add_if(city().health < 20, "engineer_desease_can_start_at_any_moment")
        keys.add_if(high_unemployment(), "engineer_much_unemployments")
        keys.add_if(need_many_workers(), "engineer_need_more_workers")
        keys.add_if(gods_are_angry(), "engineer_gods_are_angry")
        keys.add_if(sentiment < 30, "engineer_city_has_bad_reputation")
        keys.add_if(sentiment > 50, "engineer_city_is_good")
        keys.add_if(sentiment >= 30, "engineer_city_is_bad")
        keys.add_if(low_entertainment(), "engineer_low_entertainment")
        keys.add_if(sentiment > 90, "engineer_city_is_amazing")
        keys.push("engineer_i_am_works")
        return keys.pick("")
    }
}

[config_table]
function city_architect_coverage(var t : architect_coverage_config_t) {
    t {
        full_value = 255
        daily_decay = 1
        covered_from = COVERED_FROM
    }
}
