module canaanite_army

require enemy_units

[config_table]
function enemy_canaanite(var army : enemy_properties_t) {
    with (army) {
        figure_types.set(FigureType.enemy_canaanite_archer, FigureType.enemy_canaanite_sword, FigureType.none)
        percentage_type1 = 50
        percentage_type2 = 50
        percentage_type3 = 0
        army_title = 35
        layout = FormationLayout.enemy_mob
        warship = FigureType.enemy_canaanite_war_ship
        transport = FigureType.enemy_canaanite_transport_ship
    }
}

[figure(type=enemy_canaanite_archer)]
struct CanaaniteArcher : EnemyArcher {
    function config(var p : figure_canaanite_archer_static_params) {
        p.enemy_archer_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_canaanite, id = 0, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_canaanite, id = 1, max_frames = 8, loop = false)
            animations.bow_attack = Anim(pack = Pack.enemy_canaanite, id = 2, max_frames = 12)
            animations.dagger_attack = Anim(pack = Pack.enemy_canaanite, id = 3, max_frames = 7)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 50
            attack_value = 6
            defense_value = 2
            missile_defense_value = int8(1)
            missile_attack_value = int8(6)
            missile_delay = int16(50)
        }
    }
}

[figure(type=enemy_canaanite_sword)]
struct CanaaniteSword : EnemySwordsman {
    function config(var p : figure_canaanite_sword_static_params) {
        p.enemy_sword_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_canaanite, id = 4, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_canaanite, id = 5, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_canaanite, id = 6, max_frames = 10)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 90
            attack_value = 7
            defense_value = 4
            missile_defense_value = int8(2)
        }
    }
}

[figure(type=enemy_canaanite_transport_ship)]
struct CanaaniteTransportShip : EnemyTransport {
    function config(var p : figure_canaanite_transport_ship_static_params) {
        p.enemy_transport_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_canaanite, id = 0, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_canaanite, id = 1, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_canaanite, id = 2, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 15
            missile_defense_value = int8(0)
            move_cycle.add_steps([1])
        }
    }
}

[figure(type=enemy_canaanite_war_ship)]
struct CanaaniteWarShip : EnemyWarship {
    function config(var p : figure_canaanite_war_ship_static_params) {
        p.enemy_warship_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_canaanite, id = 10, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_canaanite, id = 11, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_canaanite, id = 12, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 80
            hit_points = uint16(80)
            attack_value = 80
            missile_defense_value = int8(1)
            missile_attack_value = int8(15)
            missile_delay = int16(35)
            missile_range = int8(7)
            speed = uint8(7)
            ship_steps = uint8(2)
            ship_moves = uint16(650)
        }
    }
}

[figure(type=enemy_canaanite_chariot)]
struct CanaaniteChariot : EnemyChariot {
    function config(var p : figure_canaanite_chariot_static_params) {
        p.enemy_chariot_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_canaanite, id = 13, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_canaanite, id = 14, max_frames = 12, loop = false)
            animations.attack = Anim(pack = Pack.enemy_canaanite, id = 15, max_frames = 12)
            animations.attack2 = Anim(pack = Pack.enemy_canaanite, id = 16, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 120
            attack_value = 9
            defense_value = 1
            missile_defense_value = int8(1)
        }
    }
}
