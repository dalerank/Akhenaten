module nubian_army

require enemy_units

[config_table]
function enemy_nubian(var army : enemy_properties_t) {
    army {
        figure_types = [FigureType.enemy_nubian_archer, FigureType.enemy_nubian_axeman, FigureType.none]
        percentage_type1 = 60
        percentage_type2 = 40
        percentage_type3 = 0
        army_title = 34
        layout = FormationLayout.enemy_double_line
        warship = FigureType.enemy_nubian_war_ship
        transport = FigureType.enemy_nubian_transport_ship
    }
}

[figure(type=enemy_nubian_archer)]
struct NubianArcher : EnemyArcher {
    function config(var p : figure_nubian_archer_static_params) {
        p.enemy_archer_config()
        p {
            max_damage = 50
            attack_value = 6
            defense_value = 1
            missile_defense_value = 0
            missile_attack_value = 6
            missile_delay = 50

            animations {
                Anim walk { pack = Pack.enemy_nubian; id = 0; max_frames = 12 }
                Anim death { pack = Pack.enemy_nubian; id = 1; max_frames = 8; loop = false }
                Anim attack { pack = Pack.enemy_nubian; id = 2; max_frames = 12 }
                Anim dagger_attack { pack = Pack.enemy_nubian; id = 3; max_frames = 7 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = 44 }
            }
        }
    }
}

[figure(type=enemy_nubian_axeman)]
struct NubianAxeman : EnemySwordsman {
    function config(var p : figure_nubian_axeman_static_params) {
        p.enemy_sword_config()
        p {
            max_damage = 90
            attack_value = 7
            defense_value = 2
            missile_defense_value = 0

            animations {
                Anim walk { pack = Pack.enemy_nubian; id = 4; max_frames = 12 }
                Anim death { pack = Pack.enemy_nubian; id = 5; max_frames = 8; loop = false }
                Anim attack { pack = Pack.enemy_nubian; id = 6; max_frames = 8 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = 44 }
            }
        }
    }
}

[figure(type=enemy_nubian_transport_ship)]
struct NubianTransportShip : EnemyTransport {
    function config(var p : figure_nubian_transport_ship_static_params) {
        p.enemy_transport_config()
        p {
            max_damage = 20
            missile_defense_value = 0

            animations {
                Anim swim { pack = Pack.enemy_nubian; id = 7; max_frames = 4 }
                Anim death { pack = Pack.enemy_nubian; id = 8; max_frames = 11; duration = 3; loop = false }
                Anim idle { pack = Pack.enemy_nubian; id = 9; max_frames = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = 44 }
            }

            move_cycle = [1]
        }
    }
}

[figure(type=enemy_nubian_war_ship)]
struct NubianWarShip : EnemyWarship {
    function config(var p : figure_nubian_war_ship_static_params) {
        p.enemy_warship_config()
        p {
            max_damage = 100
            attack_value = 100
            missile_defense_value = 2
            missile_attack_value = 3
            missile_delay = 50
            missile_range = 6

            animations {
                Anim swim { pack = Pack.enemy_nubian; id = 10; max_frames = 4 }
                Anim death { pack = Pack.enemy_nubian; id = 11; max_frames = 11; duration = 3; loop = false }
                Anim idle { pack = Pack.enemy_nubian; id = 12; max_frames = 1 }
            }

            hit_points = 100
            speed = 7
            ship_steps = 2
            ship_moves = 700
        }
    }
}

[figure(type=enemy_nubian_chariot)]
struct NubianChariot : EnemyChariot {
    function config(var p : figure_nubian_chariot_static_params) {
        p.enemy_chariot_config()
        p {
            max_damage = 120
            attack_value = 9
            defense_value = 3
            missile_defense_value = 0

            animations {
                Anim walk { pack = Pack.enemy_nubian; id = 13; max_frames = 12 }
                Anim death { pack = Pack.enemy_nubian; id = 14; max_frames = 12; loop = false }
                Anim attack { pack = Pack.enemy_nubian; id = 15; max_frames = 12 }
                Anim attack2 { pack = Pack.enemy_nubian; id = 16; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = 44 }
            }
        }
    }
}
