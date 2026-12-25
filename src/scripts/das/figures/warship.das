module warship

require service_walker
require figure_config

[figure(type=warship)]
struct Warship : ServiceWalker {
    function config(var p : figure_warship_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 141, max_frames = 4, duration = 10)
            animations.swim = Anim(pack = Pack.spr_main, id = 141, max_frames = 4, duration = 10)
            animations.death = Anim(pack = Pack.spr_main, id = 142, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.spr_main, id = 141, max_frames = 4, duration = 10)
            animations.idle = Anim(pack = Pack.spr_main, id = 143, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.warship))
            sounds.warship_well_fight_to_the_death = Sound(file = "warship_e01.wav", text = "#warship_well_fight_to_the_death")
            sounds.warship_enemy_is_too_much_for_us = Sound(file = "warship_e02.wav", text = "#warship_enemy_is_too_much_for_us")
            sounds.warship_enemies_coming_this_way = Sound(file = "warship_e03.wav", text = "#warship_enemies_coming_this_way")
            sounds.warship_ready_to_attack_invaders = Sound(file = "warship_e04.wav", text = "#warship_ready_to_attack_invaders")
            sounds.warship_ready_if_foes_come = Sound(file = "warship_e05.wav", text = "#warship_ready_if_foes_come")
            category = FigureCategory.armed
            max_damage = 250
            attack_value = 12
            missile_attack_value = int8(6)
            missile_delay = int16(200)
            hunt_range = int16(228)
            missile_range = int8(10)
            patrol_extra_range = int16(10)
            patrol_radius = int16(10)
            damaged_percent = int16(15)
            dock_wait_ticks = int16(50)
            face_enemy_wait = int16(19)
            face_enemy_range = int16(5)
            ram_cooldown = int16(15)
            evade_ticks = int16(75)
            evade_range = int16(18)
            shoot_ticks = int16(100)
            target_check_ticks = int16(10)
            full_moves = int16(80)
            full_steps = int16(8)
            fatigue_ticks = int16(200)
            ram_fast_percent = int16(120)
            score_loaded_transport = int8(25)
            score_land_enemy = int8(17)
            score_warship = int8(15)
            score_transport = int8(10)
            escape_distance = int16(10)
            fatigue_rest_interval = int16(40)
            fatigue_grow_interval = int16(80)
            fatigue_combat_interval = int16(20)
            fatigue_rest_amount = int8(2)
            meta.text_id = 184
            meta.help_link = "message_building_warship"
            terrain_usage = TerrainUsage.any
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
