module sled

require figure_config

function add_image(var p : figure_sled_static_params; resource : Resource; ground, ramp : string) {
    var image & = unsafe(p.resource_images.add())
    image.resource = resource
    image.ground = ground
    image.ramp = ramp
}

[figure(type=sled)]
struct Sled : FigureRecord {
    function config(var p : figure_sled_static_params) {
        with (p) {
            animations.stone = Anim(pack = Pack.spr_main, id = 167, max_frames = 1)
            animations.limestone = Anim(pack = Pack.spr_main, id = 168, max_frames = 1)
            animations.granite = Anim(pack = Pack.spr_main, id = 169, max_frames = 1)
            animations.marble = Anim(pack = Pack.spr_main, id = 170, max_frames = 1)
            animations.sandstone = Anim(pack = Pack.spr_main, id = 171, max_frames = 1)
            animations.bricks = Anim(pack = Pack.spr_main, id = 172, max_frames = 1)
            animations.stone_ramp = Anim(pack = Pack.spr_main, id = 174, max_frames = 1)
            animations.limestone_ramp = Anim(pack = Pack.spr_main, id = 175, max_frames = 1)
            animations.granite_ramp = Anim(pack = Pack.spr_main, id = 176, max_frames = 1)
            animations.marble_ramp = Anim(pack = Pack.spr_main, id = 177, max_frames = 1)
            animations.sandstone_ramp = Anim(pack = Pack.spr_main, id = 178, max_frames = 1)
            animations.bricks_ramp = Anim(pack = Pack.spr_main, id = 179, max_frames = 1)
            animations.empty = Anim(pack = Pack.spr_main, id = 173, max_frames = 1)
            animations.copper = Anim(pack = Pack.expansion_spr, id = 27, max_frames = 1)
            animations.lamps = Anim(pack = Pack.expansion_spr, id = 39, max_frames = 1)
            category = FigureCategory.inactive
            ignored_by_enemy_missiles = true
            no_portrait = true
            max_damage = 10
            terrain_usage = TerrainUsage.any
            default_image.ground = "bricks"
            default_image.ramp = "bricks_ramp"
            empty_image.ground = "empty"
            empty_image.ramp = "empty"
        }
        p.add_image(Resource.stone, "stone", "stone_ramp")
        p.add_image(Resource.limestone, "limestone", "limestone_ramp")
        p.add_image(Resource.granite, "granite", "granite_ramp")
        p.add_image(Resource.marble, "marble", "marble_ramp")
        p.add_image(Resource.sandstone, "sandstone", "sandstone_ramp")
        p.add_image(Resource.bricks, "bricks", "bricks_ramp")
        p.add_image(Resource.copper, "copper", "bricks_ramp")
        p.add_image(Resource.lamps, "lamps", "bricks_ramp")
    }
}

[figure(type=sled_puller)]
struct SledPuller : FigureRecord {
    function config(var p : figure_sled_puller_static_params) {
        with (p) {
            animations.pulling = Anim(pack = Pack.spr_main, id = 121, max_frames = 12)
            animations.front = Anim(pack = Pack.spr_main, id = 122, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.sled_puller))
            category = FigureCategory.citizen
            max_damage = 100
            flee_enemy_distance = uint8(8)
            terrain_usage = TerrainUsage.any
        }
    }
}
