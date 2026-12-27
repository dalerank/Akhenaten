module constable_walker

require law_walker
require figure_config

struct Config {
    crime_reduction : int = 100
    enemy_search_ticks : int = 10
    enemy_search_distance : int = 30
    native_distance_factor : int = 1
    enemy_distance_factor : int = 2
    animal_distance_factor : int = 3
    max_enemies : int = 100
    tomb_robber_arrest_distance : int = 22
}

let settings = Config()

let chased_animals = fixed_array(
    FigureType.crocodile, FigureType.hyena, FigureType.hippo, FigureType.lion, FigureType.scorpion, FigureType.asp,
    FigureType.mummy
)

[figure(type=constable)]
struct ConstableWalker : LawWalker {
    function config(var p : figure_static_params) {
        with (p) {
            overlay = Overlay.crime
            animations.walk = Anim(pack = Pack.spr_main, id = 20, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 21, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.spr_main, id = 22, max_frames = 6)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.constable))
            sounds.policeman_low_crime_level = Sound(file = "police_e01.WAV", text = "#policeman_low_crime_level")
            sounds.policeman_usual_crime_level = Sound(file = "police_e02.WAV", text = "#policeman_usual_crime_level")
            sounds.policeman_very_low_crime_level = Sound(file = "police_e03.WAV", text = "#policeman_very_low_crime_level")
            sounds.policeman_iam_too_busy_that_talk = Sound(file = "police_e04.WAV", text = "#policeman_iam_too_busy_that_talk")
            sounds.policeman_i_hope_my_work_is_need = Sound(file = "police_e05.WAV", text = "#policeman_i_hope_my_work_is_need")
            sounds.policeman_city_not_safety = Sound(file = "police_e06.WAV", text = "#policeman_city_not_safety")
            sounds.policeman_need_workers = Sound(file = "police_e07.WAV", text = "#policeman_need_workers")
            sounds.policeman_enemies_are_coming = Sound(file = "police_e08.WAV", text = "#policeman_enemies_are_coming")
            sounds.policeman_desease_can_start_at_any_moment = Sound(file = "police_g01.WAV", text = "#policeman_desease_can_start_at_any_moment")
            sounds.policeman_no_food_in_city = Sound(file = "police_g02.WAV", text = "#policeman_no_food_in_city")
            sounds.policeman_no_army = Sound(file = "police_g03.WAV", text = "#policeman_no_army")
            sounds.policeman_need_more_workers = Sound(file = "police_g04.WAV", text = "#policeman_need_more_workers")
            sounds.policeman_gods_are_angry = Sound(file = "police_g05.WAV", text = "#policeman_gods_are_angry")
            sounds.policeman_no_army_2 = Sound(file = "police_g06.wav", text = "#policeman_no_army_2")
            sounds.policeman_much_unemployments = Sound(file = "police_g07.WAV", text = "#policeman_much_unemployments")
            sounds.policeman_low_entertainment = Sound(file = "police_g08.WAV", text = "#policeman_low_entertainment")
            sounds.policeman_city_is_good = Sound(file = "police_g09.WAV", text = "#policeman_city_is_good")
            sounds.policeman_city_is_amazing = Sound(file = "police_g10.WAV", text = "#policeman_city_is_amazing")
            category = FigureCategory.armed
            max_damage = 20
            attack_value = 5
            defense_value = 0
            terrain_usage = TerrainUsage.roads
            max_roam_length = 640
        }
    }

    function on_patrol() : bool {
        return (int(f.action_state) != ACTION_CORPSE && !f.is_action(LawWalkerAction.created)
            && !f.is_action(LawWalkerAction.entering_exiting) && !f.is_action(LawWalkerAction.chase))
    }

    function distance_factor(var enemy : Figure) : int {
        if (enemy.figure_type == FigureType.indigenous_native
                && int(enemy.action_state) == int(NativeAction.attacking)) {
            return settings.native_distance_factor
        } elif (enemy.is_enemy_soldier) {
            return settings.enemy_distance_factor
        }
        return has_value(chased_animals, enemy.figure_type) ? settings.animal_distance_factor : 0
    }

    function closest_enemy() : int {
        var ids : array<int>
        var offsets : array<int>
        var id = next_figure(0)
        while (id != 0 && length(ids) < settings.max_enemies) {
            var enemy = figure_at(id)
            if (enemy != null && figure_view(id).targeted_by_figure_id == 0) {
                let factor = self.distance_factor(*enemy)
                if (factor > 0 && f.tile.distance_to(enemy.tile) * factor < settings.enemy_search_distance) {
                    ids.push(id)
                    offsets.push(enemy.tile.grid_offset)
                }
            }
            id = next_figure(id)
        }
        let index = empty(ids) ? -1 : f.tile.first_reachable(offsets)
        return index < 0 ? 0 : ids[index]
    }

    function look_for_enemy() {
        if (!city_is_threatened() || f.in_attack || !self.on_patrol()) {
            return
        }
        d.wait_ticks_next_target = uint8(int(d.wait_ticks_next_target) + 1)
        if (int(d.wait_ticks_next_target) < settings.enemy_search_ticks) {
            return
        }
        d.wait_ticks_next_target = uint8(0)
        let enemy_id = self.closest_enemy()
        if (enemy_id != 0) {
            f.advance_action(LawWalkerAction.chase)
            f.set_destination(figure_view(enemy_id).tile)
            f.target_figure_id = uint16(enemy_id)
            set_targeted_by(enemy_id, int(f.id))
            f.route_remove()
        }
    }

    function look_for_tomb_robber() {
        if (!game_feature("gameplay_change_tomb_robber_remake") || f.in_attack || !self.on_patrol()) {
            return
        }
        var robber = f.nearby_hostile(settings.tomb_robber_arrest_distance)
        if (robber != null && robber.arrest_tomb_robber()) {
            f.target_figure_id = uint16(0)
        }
    }

    function on_walk_cycle(finished : bool) {
        if (finished) {
            self.look_for_enemy()
        }
        self.look_for_tomb_robber()
    }

    function on_attack_tick() {
        f.play_attack_sound()
    }

    function chase() {
        f.terrain_usage = uint8(TerrainUsage.any)
        if (!f.target_alive) {
            self.return_home()
            f.roam_length = int16(0)
        }
        f.move_ticks(int(f.speed_multiplier))
        let direction = int(f.direction)
        if (direction == DIR_REROUTE || direction == DIR_CAN_NOT_REACH) {
            f.poof()
        } elif (direction == DIR_NONE) {
            f.follow_target()
        }
    }

    function request_weapons() {
        f.terrain_usage = uint8(TerrainUsage.roads)
        var yard = f.destination_yard
        if (yard != null) {
            if (int(f.direction) == DIR_NONE) {
                yard.queue_weapons(*f.home)
            } else {
                f.move_ticks(1)
                if (int(f.direction) != DIR_CAN_NOT_REACH) {
                    return
                }
            }
        }
        self.return_home()
    }

    function action() {
        if (f.is_action(LawWalkerAction.requesting_weapons) && !f.in_attack) {
            self.request_weapons()
        } else {
            self.patrol()
        }
    }

    function provide_service() : int {
        f.min_max_seen = uint8(f.reduce_crime(settings.crime_reduction))
        return 0
    }

    function phrase_key() : string {
        if (f.is_action(LawWalkerAction.chase)) {
            return "policeman_enemies_are_coming"
        }
        var keys : array<string>
        let crime = int(f.min_max_seen)
        let sentiment = city().sentiment
        if (crime < 10) {
            keys.push("policeman_very_low_crime_level")
        } elif (crime < 30) {
            keys.push("policeman_low_crime_level")
        } else {
            keys.push("policeman_usual_crime_level")
        }
        keys.add_if(mood_is(LowMoodReason.no_food), "policeman_no_food_in_city")
        if (no_army()) {
            keys.push("policeman_city_not_safety")
            keys.push("policeman_enemies_are_coming")
            keys.push("policeman_no_army")
            keys.push("policeman_no_army_2")
        }
        keys.add_if(need_workers(), "policeman_need_workers")
        keys.add_if(need_many_workers(), "policeman_need_more_workers")
        keys.add_if(city().health < 20, "policeman_desease_can_start_at_any_moment")
        keys.add_if(gods_are_angry(), "policeman_gods_are_angry")
        keys.add_if(high_unemployment(), "policeman_much_unemployments")
        keys.add_if(low_entertainment(), "policeman_low_entertainment")
        if (sentiment > 90) {
            keys.push("policeman_city_is_amazing")
        } elif (sentiment > 40) {
            keys.push("policeman_city_is_good")
        }
        keys.push("policeman_iam_too_busy_that_talk")
        keys.push("policeman_i_hope_my_work_is_need")
        return keys.pick("")
    }
}
