module phoenician_army

require enemy_units

[config_table]
function enemy_phoenician(var army : enemy_properties_t) {
    army {
        figure_types = [FigureType.enemy_phoenician_spearman, FigureType.enemy_phoenician_swordman, FigureType.none]
        percentage_type1 = 80
        percentage_type2 = 20
        percentage_type3 = 0
        army_title = 38
        layout = FormationLayout.enemy_wide_column
        warship = FigureType.enemy_phoenician_war_ship
        transport = FigureType.enemy_phoenician_transport_ship
    }
}

[figure(type=enemy_phoenician_spearman)]
struct PhoenicianSpearman : EnemySpearman {
    function config(var p : figure_enemy_spearman_static_params) {
        p.enemy_spearman_config()
        p {
            max_damage = 50
            attack_value = 6
            defense_value = 1
            missile_defense_value = 0
            missile_attack_value = 6
            missile_delay = 50

            animations {
                Anim walk { pack = Pack.enemy_phoenician; id = 0; max_frames = 12 }
                Anim death { pack = Pack.enemy_phoenician; id = 1; max_frames = 8; loop = false }
                Anim attack { pack = Pack.enemy_phoenician; id = 2; max_frames = 12 }
                Anim dagger_attack { pack = Pack.enemy_phoenician; id = 3; max_frames = 7 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = 44 }
            }
        }
    }
}

[figure(type=enemy_phoenician_swordman)]
struct PhoenicianSwordman : EnemySwordsman {
    function config(var p : figure_phoenician_swordman_static_params) {
        p.enemy_sword_config()
        p {
            max_damage = 85
            attack_value = 10
            defense_value = 2
            missile_defense_value = 3

            animations {
                Anim walk { pack = Pack.enemy_phoenician; id = 4; max_frames = 12 }
                Anim death { pack = Pack.enemy_phoenician; id = 5; max_frames = 8; loop = false }
                Anim attack { pack = Pack.enemy_phoenician; id = 6; max_frames = 9 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = 44 }
            }
        }
    }
}

[figure(type=enemy_phoenician_transport_ship)]
struct PhoenicianTransportShip : EnemyTransport {
    function config(var p : figure_phoenician_transport_ship_static_params) {
        p.enemy_transport_config()
        p {
            max_damage = 90
            missile_defense_value = 4

            animations {
                Anim swim { pack = Pack.enemy_phoenician; id = 7; max_frames = 4 }
                Anim death { pack = Pack.enemy_phoenician; id = 8; max_frames = 11; duration = 3; loop = false }
                Anim idle { pack = Pack.enemy_phoenician; id = 9; max_frames = 1 }
            }

            move_cycle = [1, 1, 1, 0]
        }
    }
}

[figure(type=enemy_phoenician_war_ship)]
struct PhoenicianWarShip : EnemyWarship {
    function config(var p : figure_phoenician_war_ship_static_params) {
        p.enemy_warship_config()
        p {
            max_damage = 350
            attack_value = 110
            missile_defense_value = 6
            missile_attack_value = 8
            missile_delay = 20
            missile_range = 6

            animations {
                Anim swim { pack = Pack.enemy_phoenician; id = 10; max_frames = 4 }
                Anim death { pack = Pack.enemy_phoenician; id = 11; max_frames = 11; duration = 3; loop = false }
                Anim idle { pack = Pack.enemy_phoenician; id = 12; max_frames = 1 }
            }

            hit_points = 350
            speed = 5
            ship_steps = 5
            ship_moves = 850
        }
    }
}

[figure(type=enemy_phoenician_chariot)]
struct PhoenicianChariot : EnemyChariot {
    function config(var p : figure_phoenician_chariot_static_params) {
        p.enemy_chariot_config()
        p {
            max_damage = 120
            attack_value = 9
            defense_value = 3
            missile_defense_value = 0

            animations {
                Anim walk { pack = Pack.enemy_phoenician; id = 13; max_frames = 12 }
                Anim death { pack = Pack.enemy_phoenician; id = 14; max_frames = 12; loop = false }
                Anim attack { pack = Pack.enemy_phoenician; id = 15; max_frames = 12 }
                Anim attack2 { pack = Pack.enemy_phoenician; id = 16; max_frames = 12 }
            }
        }
    }
}
