module kushite_army

require enemy_units

[config_table]
function enemy_kushite(var army : enemy_properties_t) {
    with (army) {
        figure_types.set(FigureType.enemy_kushite_spearman, FigureType.enemy_kushite_axeman, FigureType.none)
        percentage_type1 = 50
        percentage_type2 = 50
        percentage_type3 = 0
        army_title = 32
        layout = FormationLayout.enemy_double_line
        warship = FigureType.enemy_kushite_war_ship
        transport = FigureType.enemy_kushite_transport_ship
    }
}

[figure(type=enemy_kushite_spearman)]
struct KushiteSpearman : EnemySpearman {
    function config(var p : figure_enemy_spearman_static_params) {
        p.enemy_spearman_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_kushite, id = 0, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_kushite, id = 1, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_kushite, id = 2, max_frames = 12)
            animations.dagger_attack = Anim(pack = Pack.enemy_kushite, id = 2, max_frames = 7)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 50
            attack_value = 6
            defense_value = 4
            missile_defense_value = int8(0)
            missile_attack_value = int8(6)
            missile_delay = int16(50)
        }
    }
}

[figure(type=enemy_kushite_axeman)]
struct KushiteAxeman : EnemySwordsman {
    function config(var p : figure_kushite_axeman_static_params) {
        p.enemy_sword_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_kushite, id = 4, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_kushite, id = 5, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_kushite, id = 6, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 90
            attack_value = 7
            defense_value = 3
            missile_defense_value = int8(0)
        }
    }
}

[figure(type=enemy_kushite_transport_ship)]
struct KushiteTransportShip : EnemyTransport {
    function config(var p : figure_kushite_transport_ship_static_params) {
        p.enemy_transport_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_kushite, id = 7, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_kushite, id = 8, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_kushite, id = 9, max_frames = 1)
            max_damage = 50
            missile_defense_value = int8(1)
            move_cycle.add_steps([1])
        }
    }
}

[figure(type=enemy_kushite_war_ship)]
struct KushiteWarShip : EnemyWarship {
    function config(var p : figure_kushite_war_ship_static_params) {
        p.enemy_warship_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_kushite, id = 10, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_kushite, id = 11, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_kushite, id = 12, max_frames = 1)
            max_damage = 200
            hit_points = uint16(200)
            attack_value = 100
            missile_defense_value = int8(3)
            missile_attack_value = int8(4)
            missile_delay = int16(45)
            missile_range = int8(8)
            speed = uint8(6)
            ship_steps = uint8(3)
            ship_moves = uint16(1000)
        }
    }
}

[figure(type=enemy_kushite_chariot)]
struct KushiteChariot : EnemyChariot {
    function config(var p : figure_kushite_chariot_static_params) {
        p.enemy_chariot_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_kushite, id = 13, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_kushite, id = 14, max_frames = 12, loop = false)
            animations.attack = Anim(pack = Pack.enemy_kushite, id = 15, max_frames = 12)
            animations.attack2 = Anim(pack = Pack.enemy_kushite, id = 16, max_frames = 12)
            max_damage = 120
            attack_value = 9
            defense_value = 1
            missile_defense_value = int8(0)
        }
    }
}
