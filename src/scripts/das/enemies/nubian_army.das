module nubian_army

require enemy_units

[config_table]
function enemy_nubian(var army : enemy_properties_t) {
    with (army) {
        figure_types.set(FigureType.enemy_nubian_archer, FigureType.enemy_nubian_axeman, FigureType.none)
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
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_nubian, id = 0, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_nubian, id = 1, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_nubian, id = 2, max_frames = 12)
            animations.dagger_attack = Anim(pack = Pack.enemy_nubian, id = 3, max_frames = 7)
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

[figure(type=enemy_nubian_axeman)]
struct NubianAxeman : EnemySwordsman {
    function config(var p : figure_nubian_axeman_static_params) {
        p.enemy_sword_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_nubian, id = 4, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_nubian, id = 5, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_nubian, id = 6, max_frames = 8)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 90
            attack_value = 7
            defense_value = 2
            missile_defense_value = int8(0)
        }
    }
}

[figure(type=enemy_nubian_transport_ship)]
struct NubianTransportShip : EnemyTransport {
    function config(var p : figure_nubian_transport_ship_static_params) {
        p.enemy_transport_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_nubian, id = 7, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_nubian, id = 8, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_nubian, id = 9, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 20
            missile_defense_value = int8(0)
            move_cycle.add_steps([1])
        }
    }
}

[figure(type=enemy_nubian_war_ship)]
struct NubianWarShip : EnemyWarship {
    function config(var p : figure_nubian_war_ship_static_params) {
        p.enemy_warship_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_nubian, id = 10, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_nubian, id = 11, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_nubian, id = 12, max_frames = 1)
            max_damage = 100
            hit_points = uint16(100)
            attack_value = 100
            missile_defense_value = int8(2)
            missile_attack_value = int8(3)
            missile_delay = int16(50)
            missile_range = int8(6)
            speed = uint8(7)
            ship_steps = uint8(2)
            ship_moves = uint16(700)
        }
    }
}

[figure(type=enemy_nubian_chariot)]
struct NubianChariot : EnemyChariot {
    function config(var p : figure_nubian_chariot_static_params) {
        p.enemy_chariot_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_nubian, id = 13, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_nubian, id = 14, max_frames = 12, loop = false)
            animations.attack = Anim(pack = Pack.enemy_nubian, id = 15, max_frames = 12)
            animations.attack2 = Anim(pack = Pack.enemy_nubian, id = 16, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 120
            attack_value = 9
            defense_value = 3
            missile_defense_value = int8(0)
        }
    }
}
