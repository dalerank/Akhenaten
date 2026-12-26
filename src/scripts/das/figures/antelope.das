module antelope

require figure_config
require grazing_animal

[figure(type=antelope)]
struct Antelope : GrazingAnimal {
    override settings = GrazingConfig(impassable = TERRAIN_IMPASSABLE_ANTELOPE)

    function config(var p : figure_static_params) {
        with (p) {
            herd_size = uint8(7)
            animations.walk = Anim(pack = Pack.spr_ambient, id = 30, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_ambient, id = 31, max_frames = 8, duration = 3, loop = false)
            animations.attack = Anim(pack = Pack.spr_ambient, id = 32, max_frames = 7)
            animations.eating = Anim(pack = Pack.spr_ambient, id = 33, max_frames = 8)
            animations.idle = Anim(pack = Pack.spr_ambient, id = 34, max_frames = 8)
            animations.run = Anim(pack = Pack.spr_ambient, id = 35, max_frames = 8)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.antelope))
            category = FigureCategory.animal
            max_damage = 100
            terrain_usage = TerrainUsage.animal
            speed_mult = uint8(1)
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
