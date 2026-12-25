module libian_army

require enemy_units

[config_table]
function enemy_libian(var army : enemy_properties_t) {
    with (army) {
        figure_types.set(FigureType.enemy_libian_archer, FigureType.enemy_libian_swordman, FigureType.none)
        percentage_type1 = 50
        percentage_type2 = 50
        percentage_type3 = 0
        army_title.set_text(37, 33)
        layout = FormationLayout.enemy_double_line
        warship = FigureType.enemy_libian_war_ship
        transport = FigureType.enemy_libian_transport_ship
    }
}

[figure(type=enemy_libian_archer)]
struct LibianArcher : EnemyArcher {
    function config(var p : figure_libian_archer_static_params) {
        p.enemy_archer_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_libian, id = 0, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_libian, id = 1, max_frames = 8, loop = false)
            animations.bow_attack = Anim(pack = Pack.enemy_libian, id = 2, max_frames = 12, duration = 3, loop = false)
            animations.dagger_attack = Anim(pack = Pack.enemy_libian, id = 3, max_frames = 7)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 50
            attack_value = 6
            defense_value = 2
            missile_defense_value = int8(0)
            missile_attack_value = int8(6)
            missile_delay = int16(50)
        }
    }
}

[figure(type=enemy_libian_swordman)]
struct LibianSword : EnemySwordsman {
    function config(var p : figure_libian_sword_static_params) {
        p.enemy_sword_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_libian, id = 4, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_libian, id = 5, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_libian, id = 6, max_frames = 10)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 90
            attack_value = 7
            defense_value = 3
            missile_defense_value = int8(0)
        }
    }
}

[figure(type=enemy_libian_transport_ship)]
struct LibianTransportShip : EnemyTransport {
    function config(var p : figure_libian_transport_ship_static_params) {
        p.enemy_transport_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_libian, id = 7, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_libian, id = 8, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_libian, id = 9, max_frames = 1)
            max_damage = 20
            missile_defense_value = int8(0)
            move_cycle.add_steps([1])
        }
    }
}

[figure(type=enemy_libian_war_ship)]
struct LibianWarShip : EnemyWarship {
    function config(var p : figure_libian_war_ship_static_params) {
        p.enemy_warship_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_libian, id = 10, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_libian, id = 11, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_libian, id = 12, max_frames = 1)
            max_damage = 150
            hit_points = uint16(150)
            attack_value = 100
            missile_defense_value = int8(0)
            missile_attack_value = int8(3)
            missile_delay = int16(25)
            missile_range = int8(8)
            speed = uint8(7)
            ship_steps = uint8(2)
            ship_moves = uint16(900)
        }
    }
}

[figure(type=enemy_libian_chariot)]
struct LibianChariot : EnemyChariot {
    function config(var p : figure_libian_chariot_static_params) {
        p.enemy_chariot_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_libian, id = 13, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_libian, id = 14, max_frames = 12, loop = false)
            animations.attack = Anim(pack = Pack.enemy_libian, id = 15, max_frames = 12)
            animations.attack2 = Anim(pack = Pack.enemy_libian, id = 16, max_frames = 12)
            max_damage = 120
            attack_value = 9
            defense_value = 4
            missile_defense_value = int8(0)
        }
    }
}
