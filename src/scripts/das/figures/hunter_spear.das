module hunter_spear

require figure_config

[config_table]
function hunter_spear_rules(var t : hunter_spear_rules_t) {
    with (t) {
        speed = int16(3)
        flight_ticks = int16(104)
        image_directions = int16(32)
        orientation_mult = int16(4)
    }
}

[figure(type=hunter_spear)]
struct HunterSpear : FigureRecord {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_ambient, id = 44, max_frames = 32)
            animations.shadow = Anim(pack = Pack.spr_ambient, id = 43, max_frames = 32)
            animations.central = Anim(pack = Pack.spr_main, id = 50, max_frames = 5)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.hunter_spear))
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = int8(6)
            terrain_usage = TerrainUsage.any
        }
    }
}

[figure(type=antelope_hunter_javelin)]
struct AntelopeHunterJavelin : FigureRecord {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_ambient, id = 44, max_frames = 12)
            animations.shadow = Anim(pack = Pack.spr_ambient, id = 43, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.hunter_spear))
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = int8(6)
            terrain_usage = TerrainUsage.any
        }
    }
}
