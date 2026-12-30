module missiles

require figure_config

[config_table]
function missile_rules(var t : missile_rules_t) {
    t {
        speed = 4
        flight_ticks = 120
        max_defense = 20
        damage_base = 30
        arrow_image_offset = 16
        bolt_image_offset = 32
        image_directions = 16
        spear_image_directions = 32
        spear_orientation_mult = 4
        facing_away_penalty = 4
        single_line_bonus = 4
        mop_up_penalty = 2
        attack_timeout = 6
        docked_warship_bonus = 2
    }
}

[config_table]
function javelin_rules(var t : javelin_rules_t) {
    t {
        speed = 4
        flight_ticks = 120
        max_defense = 20
        damage_base = 20
        image_directions = 32
        orientation_mult = 4
        max_experience = 100
        attack_timeout = 6
    }
}

[figure(type=arrow)]
struct Arrow : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 6
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 0; max_frames = 12 }
                Anim shadow { pack = Pack.spr_main; id = 1; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.arrow) }
            }
        }
    }
}

[figure(type=spear)]
struct Spear : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 20
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 198; max_frames = 32 }
                Anim shadow { pack = Pack.spr_main; id = 199; max_frames = 32 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.spear) }
            }
        }
    }
}

[figure(type=javelin)]
struct Javelin : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 5
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_ambient; id = 44; max_frames = 32 }
                Anim shadow { pack = Pack.spr_ambient; id = 43; max_frames = 32 }
                Anim tower { pack = Pack.spr_main; id = 198; max_frames = 32 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.javelin) }
            }
        }
    }
}

[figure(type=bolt)]
struct Bolt : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = 100
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 0; max_frames = 16 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.bolt) }
            }
        }
    }
}
