module bedouin_army

require enemy_units

[config_table]
function enemy_bedouin(var army : enemy_properties_t) {
    army {
        figure_types = [FigureType.bedouin, FigureType.bedouin, FigureType.bedouin]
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
        p {
            max_damage = 70
            attack_value = 12
            defense_value = 0
            missile_defense_value = 0

            animations {
                Anim walk { pack = Pack.spr_ambient; id = 13; max_frames = 12 }
                Anim death { pack = Pack.spr_ambient; id = 14; max_frames = 8; loop = false }
                Anim attack { pack = Pack.spr_ambient; id = 15; max_frames = 12 }
            }

            interval_attack_delay = 25
            move_cycle = [1, 1, 2]
        }
    }
}
