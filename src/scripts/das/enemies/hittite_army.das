module hittite_army

require enemy_units

[config_table]
function enemy_hittite(var army : enemy_properties_t) {
    with (army) {
        figure_types.set(FigureType.enemy_hittite_archer, FigureType.enemy_hittite_spearman, FigureType.enemy_hittite_chariot)
        percentage_type1 = 50
        percentage_type2 = 50
        percentage_type3 = 0
        army_title = 30
        layout = FormationLayout.enemy_mob
        warship = FigureType.enemy_hittite_war_ship
        transport = FigureType.enemy_hittite_transport_ship
    }
}

[figure(type=enemy_hittite_archer)]
struct HittiteArcher : EnemyArcher {
    function config(var p : figure_hittite_archer_static_params) {
        p.enemy_archer_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_hittite, id = 0, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_hittite, id = 1, max_frames = 8, loop = false)
            animations.bow_attack = Anim(pack = Pack.enemy_hittite, id = 2, max_frames = 12)
            animations.dagger_attack = Anim(pack = Pack.enemy_hittite, id = 3, max_frames = 7)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 50
            attack_value = 6
            defense_value = 3
            missile_defense_value = int8(0)
            missile_attack_value = int8(6)
            missile_delay = int16(50)
        }
    }
}

[figure(type=enemy_hittite_spearman)]
struct HittiteSpearman : EnemySpearman {
    function config(var p : figure_enemy_spearman_static_params) {
        p.enemy_spearman_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_hittite, id = 4, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_hittite, id = 5, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_hittite, id = 6, max_frames = 8)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 50
            attack_value = 6
            defense_value = 3
            missile_defense_value = int8(0)
            missile_attack_value = int8(6)
            missile_delay = int16(50)
        }
    }
}

[figure(type=enemy_hittite_transport_ship)]
struct HittiteTransportShip : EnemyTransport {
    function config(var p : figure_hittite_transport_ship_static_params) {
        p.enemy_transport_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_hittite, id = 7, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_hittite, id = 8, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_hittite, id = 9, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 100
            missile_defense_value = int8(4)
            move_cycle.add_steps([1])
        }
    }
}

[figure(type=enemy_hittite_war_ship)]
struct HittiteWarShip : EnemyWarship {
    function config(var p : figure_hittite_war_ship_static_params) {
        p.enemy_warship_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_hittite, id = 10, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_hittite, id = 11, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_hittite, id = 12, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 250
            hit_points = uint16(250)
            attack_value = 100
            missile_defense_value = int8(4)
            missile_attack_value = int8(4)
            missile_delay = int16(35)
            missile_range = int8(11)
            speed = uint8(6)
            ship_steps = uint8(3)
            ship_moves = uint16(750)
        }
    }
}

[figure(type=enemy_hittite_chariot)]
struct HittiteChariot : EnemyChariot {
    function config(var p : figure_hittite_chariot_static_params) {
        p.enemy_chariot_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_hittite, id = 13, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_hittite, id = 14, max_frames = 12, loop = false)
            animations.attack = Anim(pack = Pack.enemy_hittite, id = 15, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 120
            attack_value = 9
            defense_value = 1
            missile_defense_value = int8(1)
        }
    }
}
