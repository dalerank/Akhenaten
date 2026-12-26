module egyptian_army

require enemy_units

[config_table]
function enemy_egyptian(var army : enemy_properties_t) {
    with (army) {
        figure_types.set(FigureType.enemy_egyptian_archer, FigureType.enemy_egyptian_spear, FigureType.enemy_egyptian_chariot)
        percentage_type1 = 80
        percentage_type2 = 20
        percentage_type3 = 0
        army_title = 40
        layout = FormationLayout.enemy_mob
        warship = FigureType.enemy_egyptian_warship
        transport = FigureType.enemy_egyptian_transport_ship
    }
}

[figure(type=enemy_egyptian_transport_ship)]
struct EgyptianTransportShip : EnemyTransport {
    function config(var p : figure_egyptian_transport_ship_static_params) {
        p.enemy_transport_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_egyptian, id = 0, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_egyptian, id = 1, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_egyptian, id = 2, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 75
            missile_defense_value = int8(3)
            move_cycle.add_steps([1])
        }
    }
}

[figure(type=enemy_egyptian_galera)]
struct EgyptianGalera : EnemyWarship {
    function config(var p : figure_egyptian_galera_static_params) {
        p.enemy_warship_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_egyptian, id = 0, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_egyptian, id = 1, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_egyptian, id = 2, max_frames = 1)
            animations.idle_ready = Anim(pack = Pack.enemy_egyptian, id = 3, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 300
            hit_points = uint16(300)
            attack_value = 100
            missile_defense_value = int8(5)
            missile_attack_value = int8(5)
            missile_delay = int16(35)
            missile_range = int8(8)
            speed = uint8(6)
            ship_steps = uint8(4)
            ship_moves = uint16(800)
        }
    }
}

[figure(type=enemy_egyptian_warship)]
struct EgyptianWarShip : EnemyWarship {
    function config(var p : figure_egyptian_war_ship_static_params) {
        p.enemy_warship_config()
        with (p) {
            animations.swim = Anim(pack = Pack.enemy_egyptian, id = 4, max_frames = 4)
            animations.death = Anim(pack = Pack.enemy_egyptian, id = 5, max_frames = 11, duration = 3, loop = false)
            animations.idle = Anim(pack = Pack.enemy_egyptian, id = 6, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 300
            hit_points = uint16(300)
            attack_value = 100
            missile_defense_value = int8(5)
            missile_attack_value = int8(5)
            missile_delay = int16(35)
            missile_range = int8(8)
            speed = uint8(6)
            ship_steps = uint8(4)
            ship_moves = uint16(800)
        }
    }
}

[figure(type=enemy_egyptian_archer)]
struct EgyptianArcher : EnemyArcher {
    function config(var p : figure_egyptian_archer_static_params) {
        p.enemy_archer_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_egyptian, id = 7, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_egyptian, id = 8, max_frames = 8, loop = false)
            animations.bow_attack = Anim(pack = Pack.enemy_egyptian, id = 9, max_frames = 12)
            animations.dagger_attack = Anim(pack = Pack.enemy_egyptian, id = 10, max_frames = 7)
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

[figure(type=enemy_egyptian_spear)]
struct EgyptianSpearman : EnemySpearman {
    function config(var p : figure_enemy_spearman_static_params) {
        p.enemy_spearman_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_egyptian, id = 11, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_egyptian, id = 12, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_egyptian, id = 13, max_frames = 8)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 50
            attack_value = 6
            defense_value = 3
            missile_defense_value = int8(1)
            missile_attack_value = int8(6)
            missile_delay = int16(50)
        }
    }
}

[figure(type=enemy_egyptian_chariot)]
struct EgyptianChariot : EnemyChariot {
    function config(var p : figure_egyptian_chariot_static_params) {
        p.enemy_chariot_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_egyptian, id = 14, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_egyptian, id = 14, max_frames = 12, loop = false)
            animations.attack = Anim(pack = Pack.enemy_egyptian, id = 15, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 120
            attack_value = 9
            defense_value = 4
            missile_defense_value = int8(0)
        }
    }
}

[figure(type=enemy_egyptian_fast_sword)]
struct EgyptianFastSword : EnemySwordsman {
    function config(var p : figure_egyptian_fast_sword_static_params) {
        p.enemy_sword_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_egyptian, id = 11, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_egyptian, id = 12, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_egyptian, id = 13, max_frames = 8)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 70
            attack_value = 7
            defense_value = 2
            missile_defense_value = int8(0)
            interval_attack_delay = uint16(20)
        }
    }
}

[figure(type=enemy_egyptian_sword)]
struct EgyptianSword : EnemySwordsman {
    function config(var p : figure_egyptian_sword_static_params) {
        p.enemy_sword_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_egyptian, id = 11, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_egyptian, id = 12, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_egyptian, id = 13, max_frames = 8)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 90
            attack_value = 7
            defense_value = 3
            missile_defense_value = int8(1)
            interval_attack_delay = uint16(25)
        }
    }
}

[figure(type=enemy_egyptian_heavy_sword)]
struct EgyptianHeavySword : EnemySwordsman {
    function config(var p : figure_egyptian_heavy_sword_static_params) {
        p.enemy_sword_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_egyptian, id = 11, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_egyptian, id = 12, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_egyptian, id = 13, max_frames = 8)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 110
            attack_value = 8
            defense_value = 4
            missile_defense_value = int8(1)
            interval_attack_delay = uint16(35)
        }
    }
}

[figure(type=enemy_egyptian_axe)]
struct EgyptianAxe : EnemySwordsman {
    function config(var p : figure_egyptian_axe_static_params) {
        p.enemy_sword_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_egyptian, id = 11, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_egyptian, id = 12, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_egyptian, id = 13, max_frames = 8)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 90
            attack_value = 8
            defense_value = 2
            missile_defense_value = int8(0)
            interval_attack_delay = uint16(25)
        }
    }
}

[figure(type=enemy_egyptian_camel)]
struct EgyptianCamel : EnemyArcher {
    function config(var p : figure_egyptian_camel_static_params) {
        p.enemy_archer_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_egyptian, id = 14, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_egyptian, id = 14, max_frames = 12, loop = false)
            animations.attack = Anim(pack = Pack.enemy_egyptian, id = 15, max_frames = 12)
            animations.bow_attack = Anim(pack = Pack.enemy_egyptian, id = 15, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 100
            attack_value = 8
            defense_value = 3
            missile_defense_value = int8(0)
            missile_attack_value = int8(7)
            missile_delay = int16(40)
        }
    }
}

[figure(type=enemy_egyptian_mounted_archer)]
struct EgyptianMountedArcher : EnemyArcher {
    function config(var p : figure_egyptian_mounted_archer_static_params) {
        p.enemy_archer_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_egyptian, id = 7, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_egyptian, id = 8, max_frames = 8, loop = false)
            animations.bow_attack = Anim(pack = Pack.enemy_egyptian, id = 9, max_frames = 12)
            animations.dagger_attack = Anim(pack = Pack.enemy_egyptian, id = 10, max_frames = 7)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 60
            attack_value = 6
            defense_value = 2
            missile_defense_value = int8(0)
            missile_attack_value = int8(7)
            missile_delay = int16(40)
        }
    }
}

[figure(type=enemy_egyptian_elephant)]
struct EgyptianElephant : FigureRecord {
    function config(var p : figure_egyptian_elephant_static_params) {
        p.enemy_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_egyptian, id = 14, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_egyptian, id = 14, max_frames = 12, loop = false)
            animations.attack = Anim(pack = Pack.enemy_egyptian, id = 15, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 250
            attack_value = 14
            defense_value = 6
            missile_defense_value = int8(2)
            interval_attack_delay = uint16(40)
        }
    }
}

[figure(type=enemy_kingdome_javelin)]
struct KingdomeJavelin : EnemySpearman {
    function config(var p : figure_enemy_spearman_static_params) {
        p.enemy_spearman_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_egyptian, id = 11, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_egyptian, id = 12, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_egyptian, id = 13, max_frames = 8)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 60
            attack_value = 6
            defense_value = 3
            missile_defense_value = int8(1)
            missile_attack_value = int8(6)
            missile_delay = int16(50)
        }
    }
}

[figure(type=enemy_kingdome_infantry)]
struct KingdomeInfantry : EnemySwordsman {
    function config(var p : figure_kingdome_infantry_static_params) {
        p.enemy_sword_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_egyptian, id = 11, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_egyptian, id = 12, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_egyptian, id = 13, max_frames = 8)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 90
            attack_value = 8
            defense_value = 4
            missile_defense_value = int8(1)
            interval_attack_delay = uint16(25)
        }
    }
}

[figure(type=enemy_kingdome_mounted)]
struct KingdomeMounted : EnemyChariot {
    function config(var p : figure_kingdome_mounted_static_params) {
        p.enemy_chariot_config()
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_egyptian, id = 14, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_egyptian, id = 14, max_frames = 12, loop = false)
            animations.attack = Anim(pack = Pack.enemy_egyptian, id = 15, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 44)
            max_damage = 120
            attack_value = 9
            defense_value = 4
            missile_defense_value = int8(0)
        }
    }
}
