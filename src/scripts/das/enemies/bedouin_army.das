module bedouin_army

require enemy_units

[config_table]
function enemy_bedouin(var army : enemy_properties_t) {
    with (army) {
        figure_types.set(FigureType.bedouin, FigureType.bedouin, FigureType.bedouin)
        percentage_type1 = 100
        percentage_type2 = 0
        percentage_type3 = 0
        army_title = 41
        layout = FormationLayout.enemy_mob
    }
}

[figure(type=bedouin)]
struct Bedouin : FigureRecord {
    function config(var p : figure_bedouin_static_params) {
        p.enemy_config()
        with (p) {
            animations.walk = Anim(pack = Pack.spr_ambient, id = 13, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_ambient, id = 14, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.spr_ambient, id = 15, max_frames = 12)
            max_damage = 70
            attack_value = 12
            defense_value = 0
            missile_defense_value = int8(0)
            interval_attack_delay = uint16(25)
            move_cycle.add_steps([1, 1, 2])
        }
    }
}
