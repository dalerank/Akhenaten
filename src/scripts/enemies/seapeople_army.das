module seapeople_army

require enemy_units

[config_table]
function enemy_seapeople(var army : enemy_properties_t) {
    army {
        figure_types = [FigureType.enemy_seapeople_archer, FigureType.enemy_seapeople_swordman, FigureType.none]
        percentage_type1 = 80
        percentage_type2 = 20
        percentage_type3 = 0
        army_title = 29
        layout = FormationLayout.column
        warship = FigureType.enemy_seapeople_war_ship
        transport = FigureType.enemy_seapeople_transport_ship
    }
}

[figure(type=enemy_seapeople_archer)]
struct SeapeopleArcher : EnemyArcher {
    function config(var p : figure_seapeople_archer_static_params) {
        p.enemy_archer_config()
        p {
            max_damage = 50
            attack_value = 6
            defense_value = 1
            missile_defense_value = 0
            missile_attack_value = 6
            missile_delay = 50

            animations {
                Anim walk { pack = Pack.enemy_seapeople; id = 0; max_frames = 12 }
                Anim death { pack = Pack.enemy_seapeople; id = 1; max_frames = 8; loop = false }
                Anim attack { pack = Pack.enemy_seapeople; id = 2; max_frames = 12 }
                Anim dagger_attack { pack = Pack.enemy_seapeople; id = 3; max_frames = 7 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = 44 }
            }
        }
    }
}

[figure(type=enemy_seapeople_swordman)]
struct SeapeopleAxeman : EnemySwordsman {
    function config(var p : figure_seapeople_axeman_static_params) {
        p.enemy_sword_config()
        p {
            max_damage = 90
            attack_value = 7
            defense_value = 2
            missile_defense_value = 0

            animations {
                Anim walk { pack = Pack.enemy_seapeople; id = 4; max_frames = 12 }
                Anim death { pack = Pack.enemy_seapeople; id = 5; max_frames = 8; loop = false }
                Anim attack { pack = Pack.enemy_seapeople; id = 6; max_frames = 9 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = 44 }
            }
        }
    }
}

[figure(type=enemy_seapeople_transport_ship)]
struct SeapeopleTransportShip : EnemyTransport {
    function config(var p : figure_seapeople_transport_ship_static_params) {
        p.enemy_transport_config()
        p {
            max_damage = 150
            missile_defense_value = 5

            animations {
                Anim swim { pack = Pack.enemy_seapeople; id = 7; max_frames = 4 }
                Anim death { pack = Pack.enemy_seapeople; id = 8; max_frames = 11; duration = 3; loop = false }
                Anim idle { pack = Pack.enemy_seapeople; id = 9; max_frames = 1 }
            }

            move_cycle = [1, 1, 0]
        }
    }
}

[figure(type=enemy_seapeople_war_ship)]
struct SeapeopleWarShip : EnemyWarship {
    function config(var p : figure_seapeople_war_ship_static_params) {
        p.enemy_warship_config()
        p {
            max_damage = 400
            attack_value = 120
            missile_defense_value = 7
            missile_attack_value = 8
            missile_delay = 15
            missile_range = 6

            animations {
                Anim swim { pack = Pack.enemy_seapeople; id = 10; max_frames = 4 }
                Anim death { pack = Pack.enemy_seapeople; id = 11; max_frames = 11; duration = 3; loop = false }
                Anim idle { pack = Pack.enemy_seapeople; id = 12; max_frames = 1 }
            }

            hit_points = 400
            speed = 5
            ship_steps = 5
            ship_moves = 850
        }
    }
}

[figure(type=enemy_seapeople_chariot)]
struct SeapeopleChariot : EnemyChariot {
    function config(var p : figure_seapeople_chariot_static_params) {
        p.enemy_chariot_config()
        p {
            max_damage = 120
            attack_value = 9
            defense_value = 3
            missile_defense_value = 0

            animations {
                Anim walk { pack = Pack.enemy_seapeople; id = 13; max_frames = 12 }
                Anim death { pack = Pack.enemy_seapeople; id = 14; max_frames = 12; loop = false }
                Anim attack { pack = Pack.enemy_seapeople; id = 15; max_frames = 12 }
                Anim attack2 { pack = Pack.enemy_seapeople; id = 16; max_frames = 12 }
            }
        }
    }
}
