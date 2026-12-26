module native

require figure_config

[figure(type=indigenous_native)]
struct Native : FigureRecord {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.enemy_barbarian, id = 3, max_frames = 12)
            animations.death = Anim(pack = Pack.enemy_barbarian, id = 4, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.enemy_barbarian, id = 5, max_frames = 12, loop = false)
            animations.cart = Anim(pack = Pack.spr_main, id = 52, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.indigenous_native))
            category = FigureCategory.native
            max_damage = 10
            max_roam_length = 800
            terrain_usage = TerrainUsage.any
        }
    }
}

[figure(type=native_trader)]
struct NativeTrader : FigureRecord {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 45, max_frames = 12)
            animations.body = Anim(pack = Pack.spr_main, id = 43)
            animations.corpse = Anim(pack = Pack.spr_main, id = 44)
            animations.cart = Anim(pack = Pack.spr_main, id = 52, max_frames = 1)
            category = FigureCategory.native
            max_damage = 10
        }
    }
}
