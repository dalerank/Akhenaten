module hyksos_army

require enemy_units

[config_table]
function enemy_hyksos(var army : enemy_properties_t) {
    with (army) {
        figure_types.set(FigureType.enemy_hyksos_archer, FigureType.enemy_hyksos_swordman, FigureType.enemy_hyksos_chariot)
        percentage_type1 = 50
        percentage_type2 = 40
        percentage_type3 = 10
        army_title = 28
        layout = FormationLayout.column
        warship = FigureType.enemy_hyksos_war_ship
        transport = FigureType.enemy_hyksos_transport_ship
    }
}

[figure(type=enemy_hyksos_archer)]
struct HyksosArcher : EnemyArcher {
    function config(var p : figure_hyksos_archer_static_params) {
        p.enemy_archer_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_hyksos, id = 0, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_hyksos, id = 1, max_frames = 8, loop = false)
            animations.bow_attack = Anim(pack = Pack.enemy_hyksos, id = 2, max_frames = 12)
            animations.dagger_attack = Anim(pack = Pack.enemy_hyksos, id = 3, max_frames = 7)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 50
            attack_value = 6
            defense_value = 1
            missile_defense_value = int8(0)
            missile_attack_value = int8(6)
            missile_delay = int16(50)
        }
    }
}

[figure(type=enemy_hyksos_swordman)]
struct HyksosSword : EnemySwordsman {
    function config(var p : figure_hyksos_sword_static_params) {
        p.enemy_sword_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_hyksos, id = 4, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_hyksos, id = 5, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_hyksos, id = 6, max_frames = 8)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 90
            attack_value = 7
            defense_value = 2
            missile_defense_value = int8(1)
        }
    }
}

[figure(type=enemy_hyksos_transport_ship)]
struct HyksosTransportShip : EnemyTransport {
    function config(var p : figure_hyksos_transport_ship_static_params) {
        p.enemy_transport_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_hyksos, id = 7, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_hyksos, id = 8, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_hyksos, id = 9, max_frames = 1)
            max_damage = 100
            missile_defense_value = int8(3)
            move_cycle.add_steps([1])
        }
    }
}

[figure(type=enemy_hyksos_war_ship)]
struct HyksosWarShip : EnemyWarship {
    function config(var p : figure_hyksos_war_ship_static_params) {
        p.enemy_warship_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_hyksos, id = 10, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_hyksos, id = 11, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_hyksos, id = 12, max_frames = 1)
            max_damage = 300
            hit_points = uint16(300)
            attack_value = 100
            missile_defense_value = int8(5)
            missile_attack_value = int8(6)
            missile_delay = int16(25)
            missile_range = int8(9)
            speed = uint8(6)
            ship_steps = uint8(4)
            ship_moves = uint16(900)
        }
    }
}

[figure(type=enemy_hyksos_chariot)]
struct HyksosChariot : EnemyChariot {
    function config(var p : figure_hyksos_chariot_static_params) {
        p.enemy_chariot_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_hyksos, id = 13, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_hyksos, id = 14, max_frames = 12, loop = false)
            animations.attack = Anim(pack = Pack.enemy_hyksos, id = 15, max_frames = 12)
            animations.attack2 = Anim(pack = Pack.enemy_hyksos, id = 16, max_frames = 12)
            max_damage = 120
            attack_value = 9
            defense_value = 3
            missile_defense_value = int8(1)
        }
    }
}
