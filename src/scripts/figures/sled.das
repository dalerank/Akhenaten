module sled

require figure_config
require figure_data

enum Action {
    following = 8
    dropped = 9
}

struct ClimbData {
    previous_part : uint16
    part : uint16
    previous_height : int16
    height : int16
    progress : int16
    total : int16
}

struct SledData {
    walk_mode : uint8
    side : uint8
    climb : ClimbData
}

struct SledImage {
    resource : Resource
    ground : string
    ramp : string
}

struct Config {
    flee_enemy_distance : int = 8
}

let settings = Config()
let empty_sled = SledImage(ground = "empty", ramp = "empty")
let brick_sled = SledImage(resource = Resource.bricks, ground = "bricks", ramp = "bricks_ramp")
let loaded_sleds = fixed_array(
    SledImage(resource = Resource.stone, ground = "stone", ramp = "stone_ramp"),
    SledImage(resource = Resource.limestone, ground = "limestone", ramp = "limestone_ramp"),
    SledImage(resource = Resource.granite, ground = "granite", ramp = "granite_ramp"),
    SledImage(resource = Resource.marble, ground = "marble", ramp = "marble_ramp"),
    SledImage(resource = Resource.sandstone, ground = "sandstone", ramp = "sandstone_ramp"),
    SledImage(resource = Resource.copper, ground = "copper", ramp = "bricks_ramp"),
    SledImage(resource = Resource.lamps, ground = "lamps", ramp = "bricks_ramp")
)

[figure(type=sled)]
struct Sled : FigureRecord {
    d : SledData?

    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            ignored_by_enemy_missiles = true
            no_portrait = true
            max_damage = 10
            terrain_usage = TerrainUsage.any
            own_height_action = int(Action.following)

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
        }
    }

    function image_keys() : SledImage {
        let leader = figure_view(f.sled_train_leader())
        if (leader != null && leader.action_state == int(LaborerAction.sled_return)) {
            return empty_sled
        }
        for (sled in loaded_sleds) {
            if (sled.resource == f.resource) {
                return sled
            }
        }
        return brick_sled
    }

    function on_ramp() : bool {
        return int(d.walk_mode) != 0 && int(d.climb.previous_height) < int(d.climb.height)
    }

    function action() {
        if (int(f.action_state) != int(Action.dropped)) {
            f.follow_train(true)
        }
    }

    function animation() {
        let keys = self.image_keys()
        f.set_animation(self.on_ramp() ? keys.ramp : keys.ground)
    }
}

[figure(type=sled_puller)]
struct SledPuller : FigureRecord {
    d : SledData?

    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 100
            terrain_usage = TerrainUsage.any
            own_height_action = int(Action.following)

            animations {
                Anim pulling { pack = Pack.spr_main; id = 121; max_frames = 12 }
                Anim front { pack = Pack.spr_main; id = 122; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.sled_puller) }
            }

            sounds {
                Sound worker_farm_is_flooded { file = "worker_e03.wav"; text = "#worker_farm_is_flooded" }
            }
        }
    }

    function flees() : bool {
        return game_feature.gameplay_change_sled_pullers_flee && f.has_enemy_near(settings.flee_enemy_distance)
    }

    function action() {
        if (int(f.action_state) == ACTION_FOLLOWER_RUNAWAY) {
            f.follower_runaway_tick()
        } elif (self.flees()) {
            f.drop_sled_train()
        } else {
            f.follow_train(false)
        }
    }

    function animation() {
        f.set_animation(int(d.side) != 0 ? "pulling" : "front")
    }
}
