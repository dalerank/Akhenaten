module assyrian_army

require enemy_units

[config_table]
function enemy_assyrian(var army : enemy_properties_t) {
    with (army) {
        figure_types.set(FigureType.enemy_assyrian_archer, FigureType.enemy_assyrian_sword, FigureType.enemy_assyrian_chariot)
        percentage_type1 = 40
        percentage_type2 = 50
        percentage_type3 = 10
        army_title = 36
        layout = FormationLayout.enemy_mob
        warship = FigureType.enemy_assyrian_war_ship
        transport = FigureType.enemy_assyrian_transport_ship
    }
}

[figure(type=enemy_assyrian_archer)]
struct AssyrianArcher : EnemyArcher {
    function config(var p : figure_assyrian_archer_static_params) {
        p.enemy_archer_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_assyrian, id = 0, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_assyrian, id = 1, max_frames = 8, loop = false)
            animations.bow_attack = Anim(pack = Pack.enemy_assyrian, id = 2, max_frames = 12)
            animations.dagger_attack = Anim(pack = Pack.enemy_assyrian, id = 3, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 54)
            max_damage = 50
            attack_value = 6
            defense_value = 2
            missile_defense_value = int8(0)
            missile_attack_value = int8(6)
            missile_delay = int16(50)
        }
    }
}

[figure(type=enemy_assyrian_sword)]
struct AssyrianSword : EnemySwordsman {
    function config(var p : figure_assyrian_sword_static_params) {
        p.enemy_sword_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_assyrian, id = 4, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_assyrian, id = 5, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_assyrian, id = 6, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 55)
            max_damage = 90
            attack_value = 7
            defense_value = 3
            missile_defense_value = int8(1)
        }
    }
}

[figure(type=enemy_assyrian_transport_ship)]
struct AssyrianTransportShip : EnemyTransport {
    function config(var p : figure_assyrian_transport_ship_static_params) {
        p.enemy_transport_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_assyrian, id = 7, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_assyrian, id = 8, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_assyrian, id = 9, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 95
            missile_defense_value = int8(4)
            move_cycle.add_steps([1])
        }
    }
}

[figure(type=enemy_assyrian_war_ship)]
struct AssyrianWarShip : EnemyWarship {
    function config(var p : figure_assyrian_war_ship_static_params) {
        p.enemy_warship_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_assyrian, id = 10, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_assyrian, id = 11, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_assyrian, id = 12, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 0
            hit_points = uint16(0)
            attack_value = 0
            missile_defense_value = int8(0)
            missile_attack_value = int8(0)
            missile_delay = int16(0)
            missile_range = int8(0)
            speed = uint8(0)
            ship_steps = uint8(0)
            ship_moves = uint16(0)
        }
    }
}

[figure(type=enemy_assyrian_chariot)]
struct AssyrianChariot : EnemyChariot {
    function config(var p : figure_assyrian_chariot_static_params) {
        p.enemy_chariot_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_assyrian, id = 13, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_assyrian, id = 14, max_frames = 12, loop = false)
            animations.attack = Anim(pack = Pack.enemy_assyrian, id = 15, max_frames = 12)
            animations.attack2 = Anim(pack = Pack.enemy_assyrian, id = 15, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 120
            attack_value = 9
            defense_value = 4
            missile_defense_value = int8(0)
        }
    }
}
