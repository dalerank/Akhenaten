module enemy_ships

require enemy_units

[config_table]
function enemy_transport_rules(var rules : enemy_transport_rules_t) {
    rules {
        soldiers_per_ship = 16
        launch_first_wait = 10
        launch_wait_step = 40
        landing_wait = 50
        evade_wait = 100
        evade_ticks = 75
        evade_range = 18
        damaged_percent = 15
        reroute_ticks = 99
        sinking_ticks = 32
        escape_distance = 10
    }
}

[config_table]
function enemy_warship_rules(var rules : enemy_warship_rules_t) {
    rules {
        launch_first_wait = 10
        launch_wait_step = 25
        reroute_ticks = 99
        damaged_percent = 15
        sinking_ticks = 32
        stay_months = 4
        attack_ticks = 50
        patrol_base_ticks = 75
        patrol_random_ticks = 30
        docked_target_reduction = 20
        ram_cooldown = 15
        evade_ticks = 75
        evade_range = 18
        escape_distance = 10
        shoot_ticks = 100
        fast_ram_percent = 20
        slow_speed_percent = 40
        full_speed_max = 18
        mode_change_ticks = 200
        score_land_enemy = 17
        score_boat = 5
        score_transport = 10
        score_loaded_transport = 25
        score_warship = 15

        speed_cycles.add(ticks = [0])
        speed_cycles.add(ticks = [0, 0, 0, 1])
        speed_cycles.add(ticks = [0, 0, 1])
        speed_cycles.add(ticks = [1, 0])
        speed_cycles.add(ticks = [1, 1, 0])
        speed_cycles.add(ticks = [1, 1, 1, 0])
        speed_cycles.add(ticks = [1])
        speed_cycles.add(ticks = [1, 1, 1, 2])
        speed_cycles.add(ticks = [1, 1, 2])
        speed_cycles.add(ticks = [1, 2])
        speed_cycles.add(ticks = [2, 2, 1])
        speed_cycles.add(ticks = [2, 2, 2, 1])
        speed_cycles.add(ticks = [2])
        speed_cycles.add(ticks = [2, 2, 2, 3])
        speed_cycles.add(ticks = [2, 2, 3])
        speed_cycles.add(ticks = [3, 2])
        speed_cycles.add(ticks = [3, 3, 2])
        speed_cycles.add(ticks = [3, 3, 3, 2])
        speed_cycles.add(ticks = [3])

        ram_divisors.add(own = [5, 3, 1, 2, 4, 2, 1, 3])
        ram_divisors.add(own = [3, 5, 3, 1, 2, 4, 2, 1])
        ram_divisors.add(own = [1, 3, 5, 3, 1, 2, 4, 2])
        ram_divisors.add(own = [2, 1, 3, 5, 3, 1, 2, 4])
        ram_divisors.add(own = [4, 2, 1, 3, 5, 3, 1, 2])
        ram_divisors.add(own = [2, 4, 2, 1, 3, 5, 3, 1])
        ram_divisors.add(own = [1, 2, 4, 2, 1, 3, 4, 3])
        ram_divisors.add(own = [3, 1, 2, 4, 3, 1, 3, 5])
    }
}

[figure(type=enemy_transport)]
struct EnemyTransportGeneric : EnemyTransport {
    function config(var p : figure_enemy_transport_generic_static_params) {
        p.enemy_transport_config()
        p {
            max_damage = 100
            missile_defense_value = 3

            animations {
                Anim swim { pack = Pack.enemy_hittite; id = 7; max_frames = 4 }
                Anim death { pack = Pack.enemy_hittite; id = 8; max_frames = 11; duration = 3; loop = false }
                Anim idle { pack = Pack.enemy_hittite; id = 9; max_frames = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = 44 }
            }

            move_cycle = [1]
        }
    }
}

[figure(type=enemy_warship)]
struct EnemyWarshipGeneric : EnemyWarship {
    function config(var p : figure_enemy_warship_generic_static_params) {
        p.enemy_warship_config()
        p {
            max_damage = 100
            attack_value = 0
            missile_defense_value = 5
            missile_attack_value = 5
            missile_delay = 35
            missile_range = 8

            animations {
                Anim swim { pack = Pack.enemy_hittite; id = 10; max_frames = 4 }
                Anim death { pack = Pack.enemy_hittite; id = 11; max_frames = 11; duration = 3; loop = false }
                Anim idle { pack = Pack.enemy_hittite; id = 12; max_frames = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = 44 }
            }

            hit_points = 100
            speed = 6
            ship_steps = 3
            ship_moves = 750
        }
    }
}
