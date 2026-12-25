module ballista

require figure_config

[config_table]
function ballista_rules(var t : ballista_rules_t) {
    with (t) {
        search_ticks = int16(20)
        aim_ticks = int16(10)
        reload_ticks = int16(23)
    }
}

[figure(type=ballista)]
struct Ballista : FigureRecord {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_ambient, id = 17, max_frames = 8)
            animations.fire = Anim(pack = Pack.spr_ambient, id = 19, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.ballista))
            category = FigureCategory.inactive
            max_damage = 100
            missile_attack_value = int8(100)
            missile_delay = int16(100)
            missile_range = int8(15)
            terrain_usage = TerrainUsage.walls
        }
    }
}
