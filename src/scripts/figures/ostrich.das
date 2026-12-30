module ostrich

require figure_config
require grazing_animal

[figure(type=ostrich)]
struct Ostrich : GrazingAnimal {
    function config(var p : figure_static_params) {
        p {
            herd_size = 7
            category = FigureCategory.animal
            max_damage = 100
            terrain_usage = TerrainUsage.animal
            speed_mult = 1

            animations {
                Anim walk { pack = Pack.spr_main; id = 156; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 157; max_frames = 8; duration = 3; loop = false }
                Anim attack { pack = Pack.spr_main; id = 158; max_frames = 7 }
                Anim eating { pack = Pack.spr_main; id = 159; max_frames = 8 }
                Anim idle { pack = Pack.spr_main; id = 160; max_frames = 8 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.ostrich) }
            }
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
