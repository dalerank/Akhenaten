module barbarian_army

require enemy_units

[config_table]
function enemy_barbarian(var army : enemy_properties_t) {
    army {
        figure_types = [FigureType.enemy_barbarian_sword, FigureType.enemy_barbarian_archer, FigureType.none]
        percentage_type1 = 80
        percentage_type2 = 20
        percentage_type3 = 0
        army_title = 28
        layout = FormationLayout.enemy_mob
        warship = FigureType.enemy_warship
        transport = FigureType.enemy_barbarian_transport_ship
    }
}

[figure(type=enemy_barbarian_archer)]
struct BarbarianArcher : EnemyArcher {
    function config(var p : figure_barbarian_archer_static_params) {
        p.enemy_archer_config()
        p {
            max_damage = 50
            attack_value = 6
            defense_value = 3
            missile_defense_value = 0
            missile_attack_value = 6
            missile_delay = 50

            animations {
                Anim walk { pack = Pack.enemy_barbarian; id = 0; max_frames = 12 }
                Anim death { pack = Pack.enemy_barbarian; id = 1; max_frames = 8; loop = false }
                Anim attack { pack = Pack.enemy_barbarian; id = 2; max_frames = 12; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = 55 }
            }
        }
    }
}

[figure(type=enemy_barbarian_sword)]
struct BarbarianSword : EnemySwordsman {
    function config(var p : figure_barbarian_sword_static_params) {
        p.enemy_sword_config()
        p {
            max_damage = 90
            attack_value = 7
            defense_value = 4
            missile_defense_value = 1

            animations {
                Anim walk { pack = Pack.enemy_barbarian; id = 3; max_frames = 12 }
                Anim death { pack = Pack.enemy_barbarian; id = 4; max_frames = 8; loop = false }
                Anim attack { pack = Pack.enemy_barbarian; id = 5; max_frames = 8; duration = 3 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = 54 }
            }

            interval_attack_delay = 25
        }
    }
}

[figure(type=enemy_barbarian_transport_ship)]
struct BarbarianTransportShip : EnemyTransport {
    function config(var p : figure_barbarian_transport_ship_static_params) {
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
