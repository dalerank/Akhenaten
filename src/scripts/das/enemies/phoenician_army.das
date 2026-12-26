module phoenician_army

require enemy_units

[config_table]
function enemy_phoenician(var army : enemy_properties_t) {
    with (army) {
        figure_types.set(FigureType.enemy_phoenician_spearman, FigureType.enemy_phoenician_swordman, FigureType.none)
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
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_phoenician, id = 0, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_phoenician, id = 1, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_phoenician, id = 2, max_frames = 12)
            animations.dagger_attack = Anim(pack = Pack.enemy_phoenician, id = 3, max_frames = 7)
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

[figure(type=enemy_phoenician_swordman)]
struct PhoenicianSwordman : EnemySwordsman {
    function config(var p : figure_phoenician_swordman_static_params) {
        p.enemy_sword_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_phoenician, id = 4, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_phoenician, id = 5, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_phoenician, id = 6, max_frames = 9)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 85
            attack_value = 10
            defense_value = 2
            missile_defense_value = int8(3)
        }
    }
}

[figure(type=enemy_phoenician_transport_ship)]
struct PhoenicianTransportShip : EnemyTransport {
    function config(var p : figure_phoenician_transport_ship_static_params) {
        p.enemy_transport_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_phoenician, id = 7, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_phoenician, id = 8, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_phoenician, id = 9, max_frames = 1)
            max_damage = 90
            missile_defense_value = int8(4)
            move_cycle.add_steps([1, 1, 1, 0])
        }
    }
}

[figure(type=enemy_phoenician_war_ship)]
struct PhoenicianWarShip : EnemyWarship {
    function config(var p : figure_phoenician_war_ship_static_params) {
        p.enemy_warship_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_phoenician, id = 10, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_phoenician, id = 11, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_phoenician, id = 12, max_frames = 1)
            max_damage = 350
            hit_points = uint16(350)
            attack_value = 110
            missile_defense_value = int8(6)
            missile_attack_value = int8(8)
            missile_delay = int16(20)
            missile_range = int8(6)
            speed = uint8(5)
            ship_steps = uint8(5)
            ship_moves = uint16(850)
        }
    }
}

[figure(type=enemy_phoenician_chariot)]
struct PhoenicianChariot : EnemyChariot {
    function config(var p : figure_phoenician_chariot_static_params) {
        p.enemy_chariot_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_phoenician, id = 13, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_phoenician, id = 14, max_frames = 12, loop = false)
            animations.attack = Anim(pack = Pack.enemy_phoenician, id = 15, max_frames = 12)
            animations.attack2 = Anim(pack = Pack.enemy_phoenician, id = 16, max_frames = 12)
            max_damage = 120
            attack_value = 9
            defense_value = 3
            missile_defense_value = int8(0)
        }
    }
}
