module roman_army

require enemy_units

[config_table]
function enemy_roman(var army : enemy_properties_t) {
    with (army) {
        figure_types.set(FigureType.enemy_roman_archer, FigureType.enemy_roman_legioner, FigureType.none)
        percentage_type1 = 50
        percentage_type2 = 50
        percentage_type3 = 0
        army_title = 37
        layout = FormationLayout.column
        warship = FigureType.enemy_roman_war_ship
        transport = FigureType.enemy_roman_transport_ship
    }
}

[figure(type=enemy_roman_archer)]
struct RomanArcher : EnemyArcher {
    function config(var p : figure_roman_archer_static_params) {
        p.enemy_archer_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_roman, id = 0, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_roman, id = 1, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_roman, id = 2, max_frames = 12)
            animations.dagger_attack = Anim(pack = Pack.enemy_roman, id = 3, max_frames = 7)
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

[figure(type=enemy_roman_legioner)]
struct RomanLegioner : EnemySwordsman {
    function config(var p : figure_roman_legioner_static_params) {
        p.enemy_sword_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_roman, id = 4, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_roman, id = 5, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_roman, id = 6, max_frames = 8)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 90
            attack_value = 7
            defense_value = 2
            missile_defense_value = int8(0)
        }
    }
}

[figure(type=enemy_roman_transport_ship)]
struct RomanTransportShip : EnemyTransport {
    function config(var p : figure_roman_transport_ship_static_params) {
        p.enemy_transport_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_roman, id = 7, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_roman, id = 8, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_roman, id = 9, max_frames = 1)
            max_damage = 60
            missile_defense_value = int8(3)
            move_cycle.add_steps([1, 1, 0])
        }
    }
}

[figure(type=enemy_roman_war_ship)]
struct RomanWarShip : EnemyWarship {
    function config(var p : figure_roman_war_ship_static_params) {
        p.enemy_warship_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_roman, id = 10, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_roman, id = 11, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_roman, id = 12, max_frames = 1)
            max_damage = 320
            hit_points = uint16(320)
            attack_value = 110
            missile_defense_value = int8(5)
            missile_attack_value = int8(5)
            missile_delay = int16(30)
            missile_range = int8(6)
            speed = uint8(4)
            ship_steps = uint8(3)
            ship_moves = uint16(700)
        }
    }
}

[figure(type=enemy_roman_chariot)]
struct RomanChariot : EnemyChariot {
    function config(var p : figure_roman_chariot_static_params) {
        p.enemy_chariot_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_roman, id = 13, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_roman, id = 14, max_frames = 12, loop = false)
            animations.attack = Anim(pack = Pack.enemy_roman, id = 15, max_frames = 12)
            animations.attack2 = Anim(pack = Pack.enemy_roman, id = 16, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 120
            attack_value = 9
            defense_value = 3
            missile_defense_value = int8(0)
        }
    }
}
