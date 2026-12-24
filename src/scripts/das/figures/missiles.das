module missiles

require figure_config

[config_table]
function missile_rules(var t : missile_rules_t) {
    with (t) {
        speed = int16(4)
        flight_ticks = int16(120)
        max_defense = int16(20)
        damage_base = int16(30)
        arrow_image_offset = int16(16)
        bolt_image_offset = int16(32)
        image_directions = int16(16)
        spear_image_directions = int16(32)
        spear_orientation_mult = int16(4)
        facing_away_penalty = int16(4)
        single_line_bonus = int16(4)
        mop_up_penalty = int16(2)
        attack_timeout = int16(6)
        docked_warship_bonus = int16(2)
    }
}

[config_table]
function javelin_rules(var t : javelin_rules_t) {
    with (t) {
        speed = int16(4)
        flight_ticks = int16(120)
        max_defense = int16(20)
        damage_base = int16(20)
        image_directions = int16(32)
        orientation_mult = int16(4)
        max_experience = int16(100)
        attack_timeout = int16(6)
    }
}

[figure(type=arrow)]
struct Arrow : FigureRecord {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 0, max_frames = 12)
            animations.shadow = Anim(pack = Pack.spr_main, id = 1, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.arrow))
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = int8(6)
            terrain_usage = TerrainUsage.any
        }
    }
}

[figure(type=spear)]
struct Spear : FigureRecord {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 198, max_frames = 32)
            animations.shadow = Anim(pack = Pack.spr_main, id = 199, max_frames = 32)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.spear))
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = int8(20)
            terrain_usage = TerrainUsage.any
        }
    }
}

[figure(type=javelin)]
struct Javelin : FigureRecord {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_ambient, id = 44, max_frames = 32)
            animations.shadow = Anim(pack = Pack.spr_ambient, id = 43, max_frames = 32)
            animations.tower = Anim(pack = Pack.spr_main, id = 198, max_frames = 32)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.javelin))
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = int8(5)
            terrain_usage = TerrainUsage.any
        }
    }
}

[figure(type=bolt)]
struct Bolt : FigureRecord {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 0, max_frames = 16)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.bolt))
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = int8(100)
            terrain_usage = TerrainUsage.any
        }
    }
}
