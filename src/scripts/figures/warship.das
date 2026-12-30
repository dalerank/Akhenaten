module warship

require service_walker
require figure_config

[figure(type=warship)]
struct Warship : ServiceWalker {
    function config(var p : figure_warship_static_params) {
        p {
            category = FigureCategory.armed
            max_damage = 250
            attack_value = 12
            missile_attack_value = 6
            missile_delay = 200
            missile_range = 10
            terrain_usage = TerrainUsage.any

            meta { text_id = 184; help_link = "message_building_warship" }

            animations {
                Anim walk { pack = Pack.spr_main; id = 141; max_frames = 4; duration = 10 }
                Anim swim { pack = Pack.spr_main; id = 141; max_frames = 4; duration = 10 }
                Anim death { pack = Pack.spr_main; id = 142; max_frames = 8; loop = false }
                Anim attack { pack = Pack.spr_main; id = 141; max_frames = 4; duration = 10 }
                Anim idle { pack = Pack.spr_main; id = 143; max_frames = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.warship) }
            }

            sounds {
                Sound warship_well_fight_to_the_death { file = "warship_e01.wav"; text = "#warship_well_fight_to_the_death" }
                Sound warship_enemy_is_too_much_for_us { file = "warship_e02.wav"; text = "#warship_enemy_is_too_much_for_us" }
                Sound warship_enemies_coming_this_way { file = "warship_e03.wav"; text = "#warship_enemies_coming_this_way" }
                Sound warship_ready_to_attack_invaders { file = "warship_e04.wav"; text = "#warship_ready_to_attack_invaders" }
                Sound warship_ready_if_foes_come { file = "warship_e05.wav"; text = "#warship_ready_if_foes_come" }
            }

            hunt_range = 228
            patrol_extra_range = 10
            patrol_radius = 10
            damaged_percent = 15
            dock_wait_ticks = 50
            face_enemy_wait = 19
            face_enemy_range = 5
            ram_cooldown = 15
            evade_ticks = 75
            evade_range = 18
            shoot_ticks = 100
            target_check_ticks = 10
            full_moves = 80
            full_steps = 8
            fatigue_ticks = 200
            ram_fast_percent = 120
            score_loaded_transport = 25
            score_land_enemy = 17
            score_warship = 15
            score_transport = 10
            escape_distance = 10
            fatigue_rest_interval = 40
            fatigue_grow_interval = 80
            fatigue_combat_interval = 20
            fatigue_rest_amount = 2
        }
    }

    function phrase_key() : string {
        var keys : array<string>
        let action = int(f.action_state)
        let fighting = action == int(WarshipAction.attacking_ship) || action == int(WarshipAction.straight)
        let looking_for_enemies = action == int(WarshipAction.hunting) || action == int(WarshipAction.patrolling)
        let resting = action == int(WarshipAction.waiting) || action == int(WarshipAction.docked)
        keys.add_if(fighting, "warship_well_fight_to_the_death")
        keys.add_if(city().invading_enemies > 0, "warship_enemies_coming_this_way")
        keys.add_if(looking_for_enemies, "warship_ready_to_attack_invaders")
        keys.add_if(resting, "warship_ready_if_foes_come")
        return keys.pick("warship_ready_if_foes_come")
    }
}
