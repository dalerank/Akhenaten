module barbarian_army

require enemy_units

[config_table]
function enemy_barbarian(var army : enemy_properties_t) {
    with (army) {
        figure_types.set(FigureType.enemy_barbarian_sword, FigureType.enemy_barbarian_archer, FigureType.none)
        percentage_type1 = 80
        percentage_type2 = 20
        percentage_type3 = 0
        army_title = 28
        layout = FormationLayout.enemy_mob
        warship = FigureType.enemy_warship
        transport = FigureType.enemy_barbarian_transport_ship
    }
}

[figure(type=enemy_barbarian_archer)]
struct BarbarianArcher : EnemyArcher {
    function config(var p : figure_barbarian_archer_static_params) {
        p.enemy_archer_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_barbarian, id = 0, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_barbarian, id = 1, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_barbarian, id = 2, max_frames = 12, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 55)
            max_damage = 50
            attack_value = 6
            defense_value = 3
            missile_defense_value = int8(0)
            missile_attack_value = int8(6)
            missile_delay = int16(50)
        }
    }
}

[figure(type=enemy_barbarian_sword)]
struct BarbarianSword : EnemySwordsman {
    function config(var p : figure_barbarian_sword_static_params) {
        p.enemy_sword_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_barbarian, id = 3, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_barbarian, id = 4, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_barbarian, id = 5, max_frames = 8, duration = 3)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 54)
            max_damage = 90
            attack_value = 7
            defense_value = 4
            missile_defense_value = int8(1)
            interval_attack_delay = uint16(25)
        }
    }
}

[figure(type=enemy_barbarian_transport_ship)]
struct BarbarianTransportShip : EnemyTransport {
    function config(var p : figure_barbarian_transport_ship_static_params) {
        p.enemy_transport_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_hittite, id = 7, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_hittite, id = 8, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_hittite, id = 9, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 100
            missile_defense_value = int8(3)
            move_cycle.add_steps([1])
        }
    }
}
