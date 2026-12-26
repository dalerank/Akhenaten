module seapeople_army

require enemy_units

[config_table]
function enemy_seapeople(var army : enemy_properties_t) {
    with (army) {
        figure_types.set(FigureType.enemy_seapeople_archer, FigureType.enemy_seapeople_swordman, FigureType.none)
        percentage_type1 = 80
        percentage_type2 = 20
        percentage_type3 = 0
        army_title = 29
        layout = FormationLayout.column
        warship = FigureType.enemy_seapeople_war_ship
        transport = FigureType.enemy_seapeople_transport_ship
    }
}

[figure(type=enemy_seapeople_archer)]
struct SeapeopleArcher : EnemyArcher {
    function config(var p : figure_seapeople_archer_static_params) {
        p.enemy_archer_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_seapeople, id = 0, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_seapeople, id = 1, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_seapeople, id = 2, max_frames = 12)
            animations.dagger_attack = Anim(pack = Pack.enemy_seapeople, id = 3, max_frames = 7)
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

[figure(type=enemy_seapeople_swordman)]
struct SeapeopleAxeman : EnemySwordsman {
    function config(var p : figure_seapeople_axeman_static_params) {
        p.enemy_sword_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_seapeople, id = 4, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_seapeople, id = 5, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_seapeople, id = 6, max_frames = 9)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 90
            attack_value = 7
            defense_value = 2
            missile_defense_value = int8(0)
        }
    }
}

[figure(type=enemy_seapeople_transport_ship)]
struct SeapeopleTransportShip : EnemyTransport {
    function config(var p : figure_seapeople_transport_ship_static_params) {
        p.enemy_transport_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_seapeople, id = 7, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_seapeople, id = 8, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_seapeople, id = 9, max_frames = 1)
            max_damage = 150
            missile_defense_value = int8(5)
            move_cycle.add_steps([1, 1, 0])
        }
    }
}

[figure(type=enemy_seapeople_war_ship)]
struct SeapeopleWarShip : EnemyWarship {
    function config(var p : figure_seapeople_war_ship_static_params) {
        p.enemy_warship_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_seapeople, id = 10, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_seapeople, id = 11, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_seapeople, id = 12, max_frames = 1)
            max_damage = 400
            hit_points = uint16(400)
            attack_value = 120
            missile_defense_value = int8(7)
            missile_attack_value = int8(8)
            missile_delay = int16(15)
            missile_range = int8(6)
            speed = uint8(5)
            ship_steps = uint8(5)
            ship_moves = uint16(850)
        }
    }
}

[figure(type=enemy_seapeople_chariot)]
struct SeapeopleChariot : EnemyChariot {
    function config(var p : figure_seapeople_chariot_static_params) {
        p.enemy_chariot_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_seapeople, id = 13, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_seapeople, id = 14, max_frames = 12, loop = false)
            animations.attack = Anim(pack = Pack.enemy_seapeople, id = 15, max_frames = 12)
            animations.attack2 = Anim(pack = Pack.enemy_seapeople, id = 16, max_frames = 12)
            max_damage = 120
            attack_value = 9
            defense_value = 3
            missile_defense_value = int8(0)
        }
    }
}
