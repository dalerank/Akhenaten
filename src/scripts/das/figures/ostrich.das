module ostrich

require figure_config
require grazing_animal

[figure(type=ostrich)]
struct Ostrich : GrazingAnimal {
    function config(var p : figure_static_params) {
        with (p) {
            herd_size = uint8(7)
            animations.walk = Anim(pack = Pack.spr_main, id = 156, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 157, max_frames = 8, duration = 3, loop = false)
            animations.attack = Anim(pack = Pack.spr_main, id = 158, max_frames = 7)
            animations.eating = Anim(pack = Pack.spr_main, id = 159, max_frames = 8)
            animations.idle = Anim(pack = Pack.spr_main, id = 160, max_frames = 8)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.ostrich))
            category = FigureCategory.animal
            max_damage = 100
            terrain_usage = TerrainUsage.animal
            speed_mult = uint8(1)
        }
    }

    function reroute_walk() {
        f.route_remove()
        self.keep_tile_direction()
    }

    function reroute_flee() {
        f.route_remove()
        self.keep_tile_direction()
        self.alert()
    }

    function animation() {
        let state = f.action
        if (state == Action.spawned) {
            return
        }
        if (state == Action.hunted || state == Action.corpse) {
            f.set_animation("death")
        } elif (state == Action.rest || state == Action.choose) {
            f.set_animation("idle")
        } elif (state == Action.graze || state == Action.at_rest) {
            f.set_animation("eating")
        } elif (state == Action.alert || state == Action.alerted_by_mate) {
            f.set_animation("eating")
            f.set_animation_frame(0)
        } else {
            f.set_animation("walk")
        }
    }
}
