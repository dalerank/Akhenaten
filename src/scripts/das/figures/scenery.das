module scenery

require figure_config

[figure(type=seagulls)]
struct Seagulls : FigureRecord {
    function config(var p : figure_static_params) {
        with (p) {
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.seagulls))
            category = FigureCategory.inactive
            max_damage = 0
            terrain_usage = TerrainUsage.any
        }
    }
}

[figure(type=fishing_point)]
struct FishingPoint : FigureRecord {
    function config(var p : figure_static_params) {
        with (p) {
            animations.point = Anim(pack = Pack.spr_ambient, id = 8, max_frames = 22, duration = 4)
            animations.bubbles = Anim(pack = Pack.spr_ambient, id = 11, max_frames = 22, duration = 4)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 95)
            category = FigureCategory.inactive
            max_damage = 100
            terrain_usage = TerrainUsage.any
            render_on_flat_tiles = true
        }
    }
}

[figure(type=bubbles)]
struct Bubbles : FigureRecord {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_ambient, id = 11, max_frames = 22, duration = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.bubbles))
            category = FigureCategory.inactive
            max_damage = 0
            terrain_usage = TerrainUsage.any
        }
    }
}

[figure(type=shipwreck)]
struct Shipwreck : FigureRecord {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_ambient, id = 0, max_frames = 36)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.shipwreck))
            category = FigureCategory.inactive
            max_damage = 10
            terrain_usage = TerrainUsage.any
        }
    }
}

[figure(type=explosion)]
struct Explosion : FigureRecord {
    function config(var p : figure_static_params) {
        with (p) {
            animations.poof = Anim(pack = Pack.spr_ambient, id = 12, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.explosion))
            category = FigureCategory.inactive
            max_damage = 0
            terrain_usage = TerrainUsage.any
        }
    }
}

[figure(type=map_flag)]
struct MapFlag : FigureRecord {
    function config(var p : figure_static_params) {
        with (p) {
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.map_flag))
            category = FigureCategory.inactive
            max_damage = 0
            terrain_usage = TerrainUsage.any
        }
    }
}
