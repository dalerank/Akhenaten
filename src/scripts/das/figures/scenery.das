module scenery

require figure_config

struct Config {
    bubble_ticks : int = 21
    cloud_ticks : int = 44
    cloud_images : int = 19
    wreck_frames : int = 36
    wreck_settled_ticks : int = 1000
}

struct CloudCenter {
    building_size : int
    tiles : int
    offset : int
}

struct CloudPart {
    to : int2
    speed : int
}

let settings = Config()

let cloud_centers = fixed_array(
    CloudCenter(building_size = 0, tiles = 0, offset = 0),
    CloudCenter(building_size = 1, tiles = 0, offset = 7),
    CloudCenter(building_size = 2, tiles = 0, offset = 14),
    CloudCenter(building_size = 3, tiles = 1, offset = 7),
    CloudCenter(building_size = 4, tiles = 1, offset = 14),
    CloudCenter(building_size = 5, tiles = 2, offset = 7)
)

let cloud_parts = fixed_array(
    CloudPart(to = int2(0, -6), speed = 1), CloudPart(to = int2(-2, -5), speed = 2),
    CloudPart(to = int2(-4, -4), speed = 1), CloudPart(to = int2(-5, -2), speed = 3),
    CloudPart(to = int2(-6, 0), speed = 2), CloudPart(to = int2(-5, -2), speed = 1),
    CloudPart(to = int2(-3, -3), speed = 3), CloudPart(to = int2(-3, -6), speed = 2),
    CloudPart(to = int2(0, 6), speed = 1), CloudPart(to = int2(2, 5), speed = 1),
    CloudPart(to = int2(4, 4), speed = 2), CloudPart(to = int2(5, 2), speed = 1),
    CloudPart(to = int2(6, 0), speed = 2), CloudPart(to = int2(5, 2), speed = 1),
    CloudPart(to = int2(3, 3), speed = 3), CloudPart(to = int2(3, 6), speed = 1)
)

function cloud_center(building_size : int) : CloudCenter {
    for (center in cloud_centers) {
        if (center.building_size == building_size) {
            return center
        }
    }
    return CloudCenter()
}

[script_call]
function spawn_explosion_cloud(at : int2; building_size : int) {
    let center = cloud_center(building_size)
    let tile = Tile(at.x, at.y)
    for (part in cloud_parts) {
        var f = figure_create(FigureType.explosion, tile + int2(center.tiles, center.tiles), DIR_TOP_RIGHT)
        if (int(f.id) != 0) {
            f.fly_to(tile + part.to, center.offset)
            f.speed_multiplier = uint8(part.speed)
        }
    }
}

function sink(figure_type : FigureType; tile : Tile) {
    var f = figure_create(figure_type, tile, DIR_TOP_RIGHT)
    if (int(f.id) != 0) {
        f.set_animation("walk")
    }
}

[script_call]
function spawn_shipwreck(at : int2) {
    let tile = Tile(at.x, at.y)
    sink(FigureType.bubbles, tile)
    sink(FigureType.shipwreck, tile)
}

[script_call]
function spawn_seagulls(at : int2) {
    random_next()
    var f = figure_create(FigureType.seagulls, Tile(at.x, at.y), DIR_TOP_RIGHT)
    f.set_animation_frame(random_byte() & 31)
    f.progress_on_tile = uint8(random_byte() & 7)
}

struct Scenery : FigureRecord {
    function show_image(key : string; frame : int) {
        f.main_image_id = uint16(f.first_image(key) + frame)
    }

    function image() {
    }
}

[figure(type=seagulls)]
struct Seagulls : Scenery {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 0
            terrain_usage = TerrainUsage.any

            animations {
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.seagulls) }
            }
        }
    }

    function hover() {
        f.terrain_usage = uint8(TerrainUsage.any)
        f.use_cross_country = true
        f.set_flag(FIGURE_FLAG_INVISIBLE, true)
    }

    function create() {
        self.hover()
    }

    function action() {
        self.hover()
    }

    function animation() {
    }
}

[figure(type=fishing_point)]
struct FishingPoint : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 100
            terrain_usage = TerrainUsage.any
            render_on_flat_tiles = true

            animations {
                Anim point { pack = Pack.spr_ambient; id = 8; max_frames = 22; duration = 4 }
                Anim bubbles { pack = Pack.spr_ambient; id = 11; max_frames = 22; duration = 4 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = 95 }
            }
        }
    }
}

[figure(type=bubbles)]
struct Bubbles : Scenery {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 0
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_ambient; id = 11; max_frames = 22; duration = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.bubbles) }
            }
        }
    }

    function action() {
        if (int(f.wait_ticks) > settings.bubble_ticks) {
            f.poof()
        }
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
    }

    function animation() {
        self.show_image("walk", int(f.wait_ticks) + 1)
    }
}

[figure(type=shipwreck)]
struct Shipwreck : Scenery {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 10
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_ambient; id = 0; max_frames = 36 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.shipwreck) }
            }
        }
    }

    function create() {
        f.set_move_type(MOVE_DEEPWATER)
        f.wait_ticks = int16(0)
        f.progress_on_tile = uint8(0)
    }

    function action() {
        f.set_flag(FIGURE_FLAG_INVISIBLE, false)
        f.height_adjusted_ticks = uint8(0)
        f.set_move_type(MOVE_DEEPWATER)
        f.progress_on_tile = uint8(int(f.progress_on_tile) + 1)
        if (int(f.progress_on_tile) >= settings.wreck_frames) {
            f.poof()
        } elif (int(f.wait_ticks) < settings.wreck_settled_ticks) {
            f.settle_wreck()
            f.wait_ticks = int16(settings.wreck_settled_ticks)
        }
    }

    function animation() {
        self.show_image("walk", int(f.progress_on_tile))
    }
}

[figure(type=explosion)]
struct Explosion : Scenery {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 0
            terrain_usage = TerrainUsage.any

            animations {
                Anim poof { pack = Pack.spr_ambient; id = 12; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.explosion) }
            }
        }
    }

    function action() {
        f.use_cross_country = true
        f.progress_on_tile = uint8(int(f.progress_on_tile) + 1)
        if (int(f.progress_on_tile) > settings.cloud_ticks) {
            f.poof()
        }
        f.move_cross_country(int(f.speed_multiplier))
    }

    function animation() {
        self.show_image("poof", min(int(f.progress_on_tile) / 2, settings.cloud_images))
    }
}

[figure(type=map_flag)]
struct MapFlag : FigureRecord {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.inactive
            max_damage = 0
            terrain_usage = TerrainUsage.any

            animations {
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.map_flag) }
            }
        }
    }
}
