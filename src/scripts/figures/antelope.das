module antelope

require figure_config
require grazing_animal

[figure(type=antelope)]
struct Antelope : GrazingAnimal {
    override settings = GrazingConfig(impassable = TERRAIN_IMPASSABLE_ANTELOPE)

    function config(var p : figure_static_params) {
        p {
            herd_size = 7
            category = FigureCategory.animal
            max_damage = 100
            terrain_usage = TerrainUsage.animal
            speed_mult = 1

            animations {
                Anim walk { pack = Pack.spr_ambient; id = 30; max_frames = 12 }
                Anim death { pack = Pack.spr_ambient; id = 31; max_frames = 8; duration = 3; loop = false }
                Anim attack { pack = Pack.spr_ambient; id = 32; max_frames = 7 }
                Anim eating { pack = Pack.spr_ambient; id = 33; max_frames = 8 }
                Anim idle { pack = Pack.spr_ambient; id = 34; max_frames = 8 }
                Anim run { pack = Pack.spr_ambient; id = 35; max_frames = 8 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.antelope) }
            }
        }
    }

    function animation() {
        let state = f.action
        if (state == Action.spawned) {
            return
        }
        if (state == Action.hunted || state == Action.corpse) {
            f.set_animation("death")
        } elif (state == Action.rest) {
            f.set_animation("idle")
        } elif (state == Action.graze || state == Action.at_rest) {
            f.set_animation("eating")
        } elif (state == Action.choose || state == Action.alert || state == Action.alerted_by_mate) {
            f.set_animation("walk")
            f.set_animation_frame(0)
        } elif (state == Action.flee || state == Action.stampede) {
            f.set_animation("run")
        } else {
            f.set_animation("walk")
        }
    }
}
