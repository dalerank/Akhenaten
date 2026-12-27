module sled

require figure_config

[figure(type=sled)]
struct Sled : FigureRecord {
    function config(var p : figure_sled_static_params) {
        p {
            category = FigureCategory.inactive
            ignored_by_enemy_missiles = true
            no_portrait = true
            max_damage = 10
            terrain_usage = TerrainUsage.any

            animations {
                Anim stone { pack = Pack.spr_main; id = 167; max_frames = 1 }
                Anim limestone { pack = Pack.spr_main; id = 168; max_frames = 1 }
                Anim granite { pack = Pack.spr_main; id = 169; max_frames = 1 }
                Anim marble { pack = Pack.spr_main; id = 170; max_frames = 1 }
                Anim sandstone { pack = Pack.spr_main; id = 171; max_frames = 1 }
                Anim bricks { pack = Pack.spr_main; id = 172; max_frames = 1 }
                Anim stone_ramp { pack = Pack.spr_main; id = 174; max_frames = 1 }
                Anim limestone_ramp { pack = Pack.spr_main; id = 175; max_frames = 1 }
                Anim granite_ramp { pack = Pack.spr_main; id = 176; max_frames = 1 }
                Anim marble_ramp { pack = Pack.spr_main; id = 177; max_frames = 1 }
                Anim sandstone_ramp { pack = Pack.spr_main; id = 178; max_frames = 1 }
                Anim bricks_ramp { pack = Pack.spr_main; id = 179; max_frames = 1 }
                Anim empty { pack = Pack.spr_main; id = 173; max_frames = 1 }
                Anim copper { pack = Pack.expansion_spr; id = 27; max_frames = 1 }
                Anim lamps { pack = Pack.expansion_spr; id = 39; max_frames = 1 }
            }

            default_image { ground = "bricks"; ramp = "bricks_ramp" }
            empty_image { ground = "empty"; ramp = "empty" }

            resource_images.add(resource = Resource.stone, ground = "stone", ramp = "stone_ramp")
            resource_images.add(resource = Resource.limestone, ground = "limestone", ramp = "limestone_ramp")
            resource_images.add(resource = Resource.granite, ground = "granite", ramp = "granite_ramp")
            resource_images.add(resource = Resource.marble, ground = "marble", ramp = "marble_ramp")
            resource_images.add(resource = Resource.sandstone, ground = "sandstone", ramp = "sandstone_ramp")
            resource_images.add(resource = Resource.bricks, ground = "bricks", ramp = "bricks_ramp")
            resource_images.add(resource = Resource.copper, ground = "copper", ramp = "bricks_ramp")
            resource_images.add(resource = Resource.lamps, ground = "lamps", ramp = "bricks_ramp")
        }
    }
}

[figure(type=sled_puller)]
struct SledPuller : FigureRecord {
    function config(var p : figure_sled_puller_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 100
            terrain_usage = TerrainUsage.any

            animations {
                Anim pulling { pack = Pack.spr_main; id = 121; max_frames = 12 }
                Anim front { pack = Pack.spr_main; id = 122; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.sled_puller) }
            }

            flee_enemy_distance = 8
        }
    }
}
