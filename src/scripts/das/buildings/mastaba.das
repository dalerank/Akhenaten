module mastaba

require monument

struct Config {
    part_size : int = 2
    bricks_per_block : int = 200
    inner_images : int = 7
}

let settings = Config()

struct Site {
    size : int2
    pivot : int2
}

function architect_phase(var phases : monument_phase_list_16; id : int; architects : int) {
    var phase & = unsafe(phases.add(id = id))
    phase.resources.put(0, resource = Resource.none, count = architects)
}

function brick_phase(var phases : monument_phase_list_16; id : int; blocks : int; clay : int) {
    var phase & = unsafe(phases.add(id = id, blocks = blocks))
    var slot = 0
    phase.resources.put(slot++, resource = Resource.none, count = 1)
    if (clay > 0) {
        phase.resources.put(slot++, resource = Resource.clay, count = clay)
    }
    phase.resources.put(slot++, resource = Resource.bricks, count = blocks * settings.bricks_per_block)
    phase.workers.put(0, figure = FigureType.bricklayer, count = 1)
    phase.workers.put(1, figure = FigureType.laborer, count = 1)
}

function add_row(var parts : mastaba_part_list_40; part_type : BuildingType; y : int; columns : array<int>) {
    for (x in columns) {
        parts.add(part_type = part_type, offset = int2(x, y))
    }
}

function site_from(parts : mastaba_part_list_40; camera : int) : Site {
    var near, far : int2
    for (i in range(length(parts))) {
        if (!parts[i].base) {
            let offset = int2(parts[i].offset.x, parts[i].offset.y)
            near = min(near, offset)
            far = max(far, offset)
        }
    }
    let size = far - near + int2(settings.part_size)
    if (camera == 1) {
        return Site(size = size.yx, pivot = int2(-near.y, far.x))
    } elif (camera == 2) {
        return Site(size = size, pivot = far)
    } elif (camera == 3) {
        return Site(size = size.yx, pivot = int2(far.y, -near.x))
    }
    return Site(size = size, pivot = -near)
}

function facing_site(params; orientation : int) : Site {
    let camera = camera_orientation() / 2
    if (orientation == 0) {
        return site_from(params.config_north, camera)
    } elif (orientation == 1) {
        return site_from(params.config_east, camera)
    } elif (orientation == 2) {
        return site_from(params.config_south, camera)
    }
    return site_from(params.config_west, camera)
}

function planned_site(p : PlannerPreview) : Site {
    let params & = unsafe(building_params(p.building_type))
    if (p.building_type == BuildingType.small_mastaba) {
        return facing_site(params.small_mastaba(), p.absolute_orientation)
    } elif (p.building_type == BuildingType.medium_mastaba) {
        return facing_site(params.medium_mastaba(), p.absolute_orientation)
    }
    return facing_site(params.large_mastaba(), p.absolute_orientation)
}

function ghost_image_offset(tile, size : int2) : int {
    let last = size - int2(1)
    if (tile == int2(0, 0)) {
        return 0
    } elif (tile == int2(0, last.y)) {
        return -2
    } elif (tile == last) {
        return -4
    } elif (tile == int2(last.x, 0)) {
        return -6
    } elif (tile.x == 0) {
        return -1
    } elif (tile.x == last.x) {
        return -5
    } elif (tile.y == 0) {
        return -7
    } elif (tile.y == last.y) {
        return -3
    }
    return 5 + (tile.x + tile.y) % settings.inner_images
}

struct MastabaBlock : Monument {
    function complete_construction() {
        post_city_message(MesageCategory.monuments, "message_history_mastaba", int(b.building_type), b.tile, true,
            "message_building_mastaba")
    }
}

[building(types=(
    small_mastaba_side, small_mastaba_wall, small_mastaba_entrance,
    medium_mastaba_side, medium_mastaba_wall, medium_mastaba_entrance,
    large_mastaba_side, large_mastaba_wall, large_mastaba_entrance
))]
struct MastabaPart : MastabaBlock {
    function config(var p : building_static_params) {
        p.building_size = settings.part_size
    }
}

struct Mastaba : MastabaBlock {
    function mastaba_config(var p : building_static_params) {
        self.monument_config(p, "message_building_mastaba")
        p {
            building_size = settings.part_size

            flags { allow_rotate = true }

            animations {
                Anim preview { pack = Pack.mastaba; id = 2; offset = 7 }
                Anim base { pack = Pack.mastaba; id = 2; offset = 7 }
                Anim base_bricks { pack = Pack.mastaba; id = 1 }
                Anim base_grounded { path = "mastaba/pyramid_phase_one_00013" }
                Anim clear_land { pack = Pack.mastaba; id = 2; offset = 12 }
                Anim image_stick { path = "pharaoh_general/plazatiles_00064" }
                Anim empty_land { path = "mastaba/mastaba_00109" }
                Anim enter { pack = Pack.mastaba; id = 114 }
            }
        }
    }

    function setup_preview_graphics(var p : PlannerPreview) {
        let site = planned_site(p)
        p.pivot = site.pivot
        p.init_tiles(site.size.x, site.size.y)
    }

    function ghost_preview(var p : PlannerPreview) {
        let site = planned_site(p)
        let image = building_params(p.building_type).first_image("base")
        for (x in range(site.size.x)) {
            for (y in range(site.size.y)) {
                let step = int2(x, y) - site.pivot
                p.draw_ghost(p.pixel + int2(30 * (step.x - step.y), 15 * (step.x + step.y)),
                    image + ghost_image_offset(int2(x, y), site.size))
            }
        }
    }
}

[building(type=small_mastaba)]
struct SmallMastaba : Mastaba {
    function config(var p : building_static_params) {
        self.mastaba_config(p)
        p {
            info_title_id = "#building_small_mastaba"

            small_mastaba {
                init_tiles = (10, 4)
                part_count = 10
                brick_layers = 6
                entry_part = 8

                entry_points.add_entries(8, 1, 6)

                part_pairs.add_pairs([
                    int2(1, 2), int2(3, 4), int2(0, 5), int2(6, 7), int2(8, 9)
                ])

                part_layout.add(part = 0, hint = "door", x = 0, y = 0)
                part_layout.add(part = 1, hint = "top-right end", x = -2, y = -4)
                part_layout.add(part = 2, hint = "top-right end", x = 0, y = -4)
                part_layout.add(part = 3, hint = "inner", x = -2, y = -2)
                part_layout.add(part = 4, hint = "inner", x = 0, y = -2)
                part_layout.add(part = 5, hint = "inner", x = -2, y = 0)
                part_layout.add(part = 6, hint = "inner", x = -2, y = 2)
                part_layout.add(part = 7, hint = "inner", x = 0, y = 2)
                part_layout.add(part = 8, hint = "bottom-left end", x = -2, y = 4)
                part_layout.add(part = 9, hint = "bottom-left end", x = 0, y = 4)

                construction.phases.architect_phase(id = 0, architects = 1)
                construction.phases.architect_phase(id = 1, architects = 1)
                construction.phases.brick_phase(id = 2, blocks = 9, clay = 0)
                construction.phases.brick_phase(id = 3, blocks = 9, clay = 2000)
                construction.phases.brick_phase(id = 4, blocks = 9, clay = 1600)
                construction.phases.brick_phase(id = 5, blocks = 9, clay = 1200)
                construction.phases.brick_phase(id = 6, blocks = 9, clay = 800)
                construction.phases.brick_phase(id = 7, blocks = 10, clay = 400)
                construction.phases.architect_phase(id = 8, architects = 0)

                config_north.add(part_type = BuildingType.small_mastaba, offset = (-1, -1), base = true)
                config_north.add_row(BuildingType.small_mastaba, 0, [2])
                config_north.add_row(BuildingType.small_mastaba_wall, 2, [0, 2])
                config_north.add_row(BuildingType.small_mastaba_entrance, 4, [2])
                config_north.add_row(BuildingType.small_mastaba_wall, 4, [0])
                config_north.add_row(BuildingType.small_mastaba_wall, 6, [0, 2])
                config_north.add_row(BuildingType.small_mastaba_side, 8, [0, 2])

                config_east.add_row(BuildingType.small_mastaba, 0, [-2])
                config_east.add(part_type = BuildingType.small_mastaba, offset = (-1, -1), base = true)
                config_east.add_row(BuildingType.small_mastaba_wall, 2, [0, -2])
                config_east.add_row(BuildingType.small_mastaba_entrance, 4, [0])
                config_east.add_row(BuildingType.small_mastaba_wall, 4, [-2])
                config_east.add_row(BuildingType.small_mastaba_wall, 6, [0, -2])
                config_east.add_row(BuildingType.small_mastaba_side, 8, [0, -2])

                config_south.add_row(BuildingType.small_mastaba, -8, [-2, 0])
                config_south.add_row(BuildingType.small_mastaba_wall, -2, [0, -2])
                config_south.add_row(BuildingType.small_mastaba_entrance, -4, [0])
                config_south.add_row(BuildingType.small_mastaba_wall, -4, [-2])
                config_south.add_row(BuildingType.small_mastaba_wall, -6, [0, -2])
                config_south.add_row(BuildingType.small_mastaba_side, 0, [-2])
                config_south.add(part_type = BuildingType.small_mastaba, offset = (-1, -1), base = true)

                config_west.add_row(BuildingType.small_mastaba, -8, [0, 2])
                config_west.add_row(BuildingType.small_mastaba_wall, -6, [0, 2])
                config_west.add_row(BuildingType.small_mastaba_entrance, -4, [2])
                config_west.add_row(BuildingType.small_mastaba_wall, -4, [0])
                config_west.add_row(BuildingType.small_mastaba_wall, -2, [0, 2])
                config_west.add_row(BuildingType.small_mastaba_side, 0, [2])
                config_west.add(part_type = BuildingType.small_mastaba, offset = (-1, -1), base = true)
            }
        }
    }
}

[building(type=medium_mastaba)]
struct MediumMastaba : Mastaba {
    function config(var p : building_static_params) {
        self.mastaba_config(p)
        p {
            info_title_id = "#building_medium_mastaba"

            medium_mastaba {
                init_tiles = (14, 6)
                part_count = 21
                brick_layers = 6
                entry_part = 19

                entry_points.add_entries(19, 1, 6)

                part_pairs.add_pairs([
                    int2(11, 12), int2(13, 10), int2(1, 2), int2(3, 4), int2(15, 14), int2(0, 5),
                    int2(6, 7), int2(8, 9), int2(17, 16), int2(19, 20)
                ])

                part_layout.add(part = 0, hint = "door", x = 0, y = 0)
                part_layout.add(part = 1, hint = "inner", x = -2, y = -4)
                part_layout.add(part = 2, hint = "inner", x = 0, y = -4)
                part_layout.add(part = 3, hint = "inner", x = -2, y = -2)
                part_layout.add(part = 4, hint = "inner", x = 0, y = -2)
                part_layout.add(part = 5, hint = "inner", x = -2, y = 0)
                part_layout.add(part = 6, hint = "inner", x = -2, y = 2)
                part_layout.add(part = 7, hint = "inner", x = 0, y = 2)
                part_layout.add(part = 8, hint = "inner", x = -2, y = 4)
                part_layout.add(part = 9, hint = "inner", x = 0, y = 4)
                part_layout.add(part = 10, hint = "top-right end", x = -4, y = -6)
                part_layout.add(part = 11, hint = "top-right end", x = -2, y = -6)
                part_layout.add(part = 12, hint = "top-right end", x = 0, y = -6)
                part_layout.add(part = 13, hint = "inner", x = -4, y = -4)
                part_layout.add(part = 14, hint = "inner", x = -4, y = -2)
                part_layout.add(part = 15, hint = "inner", x = -4, y = 0)
                part_layout.add(part = 16, hint = "inner", x = -4, y = 2)
                part_layout.add(part = 17, hint = "inner", x = -4, y = 4)
                part_layout.add(part = 18, hint = "bottom-left end", x = -4, y = 6)
                part_layout.add(part = 19, hint = "bottom-left end", x = -2, y = 6)
                part_layout.add(part = 20, hint = "bottom-left end", x = 0, y = 6)

                construction.phases.architect_phase(id = 0, architects = 1)
                construction.phases.architect_phase(id = 1, architects = 1)
                construction.phases.brick_phase(id = 2, blocks = 20, clay = 0)
                construction.phases.brick_phase(id = 3, blocks = 20, clay = 4000)
                construction.phases.brick_phase(id = 4, blocks = 20, clay = 3200)
                construction.phases.brick_phase(id = 5, blocks = 20, clay = 2400)
                construction.phases.brick_phase(id = 6, blocks = 20, clay = 1600)
                construction.phases.brick_phase(id = 7, blocks = 21, clay = 800)
                construction.phases.architect_phase(id = 8, architects = 0)

                config_north.add(part_type = BuildingType.medium_mastaba, offset = (-1, -1), base = true)
                config_north.add_row(BuildingType.medium_mastaba, 0, [2])
                config_north.add_row(BuildingType.medium_mastaba_side, 0, [4])
                config_north.add_row(BuildingType.medium_mastaba_wall, 2, [0, 2, 4])
                config_north.add_row(BuildingType.medium_mastaba_wall, 4, [0, 2, 4])
                config_north.add_row(BuildingType.medium_mastaba_entrance, 6, [4])
                config_north.add_row(BuildingType.medium_mastaba_wall, 6, [0, 2])
                config_north.add_row(BuildingType.medium_mastaba_wall, 8, [0, 2, 4])
                config_north.add_row(BuildingType.medium_mastaba_side, 10, [0, 2, 4])
                config_north.add_row(BuildingType.medium_mastaba_side, 12, [0, 2, 4])

                config_east.add_row(BuildingType.medium_mastaba, 0, [-2, -4])
                config_east.add(part_type = BuildingType.medium_mastaba, offset = (-1, -1), base = true)
                config_east.add_row(BuildingType.medium_mastaba_wall, 2, [0, -2, -4])
                config_east.add_row(BuildingType.medium_mastaba_wall, 4, [0, -2, -4])
                config_east.add_row(BuildingType.medium_mastaba_entrance, 6, [0])
                config_east.add_row(BuildingType.medium_mastaba_wall, 6, [-2, -4])
                config_east.add_row(BuildingType.medium_mastaba_wall, 8, [0, -2, -4])
                config_east.add_row(BuildingType.medium_mastaba_side, 10, [0, -2, -4])
                config_east.add_row(BuildingType.medium_mastaba_side, 12, [0, -2, -4])

                config_south.add_row(BuildingType.medium_mastaba, -12, [-4])
                config_south.add_row(BuildingType.medium_mastaba_side, -12, [-2, 0])
                config_south.add_row(BuildingType.medium_mastaba_wall, -10, [0, -2, -4])
                config_south.add_row(BuildingType.medium_mastaba_wall, -8, [0, -2, -4])
                config_south.add_row(BuildingType.medium_mastaba_entrance, -6, [0])
                config_south.add_row(BuildingType.medium_mastaba_wall, -6, [-2, -4])
                config_south.add_row(BuildingType.medium_mastaba_wall, -4, [0, -2, -4])
                config_south.add_row(BuildingType.medium_mastaba_wall, -2, [0, -2, -4])
                config_south.add_row(BuildingType.medium_mastaba_side, 0, [-2, -4])
                config_south.add(part_type = BuildingType.medium_mastaba, offset = (-1, -1), base = true)

                config_west.add_row(BuildingType.medium_mastaba, -12, [0])
                config_west.add_row(BuildingType.medium_mastaba_side, -12, [2, 4])
                config_west.add_row(BuildingType.medium_mastaba_wall, -10, [0, 2, 4])
                config_west.add_row(BuildingType.medium_mastaba_wall, -8, [0, 2, 4])
                config_west.add_row(BuildingType.medium_mastaba_entrance, -6, [4])
                config_west.add_row(BuildingType.medium_mastaba_wall, -6, [2, 0])
                config_west.add_row(BuildingType.medium_mastaba_wall, -4, [0, 2, 4])
                config_west.add_row(BuildingType.medium_mastaba_wall, -2, [0, 2, 4])
                config_west.add_row(BuildingType.medium_mastaba_side, 0, [2, 4])
                config_west.add(part_type = BuildingType.medium_mastaba, offset = (-1, -1), base = true)
            }
        }
    }
}

[building(type=large_mastaba)]
struct LargeMastaba : Mastaba {
    function config(var p : building_static_params) {
        self.mastaba_config(p)
        p {
            info_title_id = "#building_large_mastaba"

            large_mastaba {
                init_tiles = (18, 8)
                part_count = 36
                brick_layers = 12
                entry_part = 33

                entry_points.add_entries(33, 1, 6)
                entry_points.add_entries(18, 7, 12)

                part_pairs.add_pairs([
                    int2(21, 22), int2(23, 24), int2(25, 10), int2(11, 12), int2(26, 13), int2(1, 2),
                    int2(27, 14), int2(3, 4), int2(28, 15), int2(0, 5), int2(29, 16), int2(6, 7),
                    int2(30, 17), int2(8, 9), int2(31, 18), int2(19, 20), int2(32, 33), int2(34, 35)
                ])

                part_layout.add(part = 0, hint = "door", x = 0, y = 0)
                part_layout.add(part = 1, hint = "inner, two layers", x = -2, y = -4, layers = 1)
                part_layout.add(part = 2, hint = "inner, two layers", x = 0, y = -4, layers = 1, decor = true)
                part_layout.add(part = 3, hint = "inner, two layers", x = -2, y = -2, layers = 1)
                part_layout.add(part = 4, hint = "inner, two layers", x = 0, y = -2, layers = 1, decor = true)
                part_layout.add(part = 5, hint = "inner, two layers", x = -2, y = 0, layers = 1, decor = true)
                part_layout.add(part = 6, hint = "inner, two layers", x = -2, y = 2, layers = 1)
                part_layout.add(part = 7, hint = "inner, two layers", x = 0, y = 2, layers = 1, decor = true)
                part_layout.add(part = 8, hint = "inner, two layers", x = -2, y = 4, layers = 1)
                part_layout.add(part = 9, hint = "inner, two layers", x = 0, y = 4, layers = 1, decor = true)
                part_layout.add(part = 10, hint = "top-right end, two layers", x = -4, y = -6, layers = 1)
                part_layout.add(part = 11, hint = "top-right end, two layers", x = -2, y = -6, layers = 1)
                part_layout.add(part = 12, hint = "top-right end, two layers", x = 0, y = -6, layers = 1, decor = true)
                part_layout.add(part = 13, hint = "inner, two layers", x = -4, y = -4, layers = 1)
                part_layout.add(part = 14, hint = "inner, two layers", x = -4, y = -2, layers = 1)
                part_layout.add(part = 15, hint = "inner, two layers", x = -4, y = 0, layers = 1)
                part_layout.add(part = 16, hint = "inner, two layers", x = -4, y = 2, layers = 1)
                part_layout.add(part = 17, hint = "inner, two layers", x = -4, y = 4, layers = 1)
                part_layout.add(part = 18, hint = "bottom-left end, two layers", x = -4, y = 6, layers = 1)
                part_layout.add(part = 19, hint = "bottom-left end, two layers", x = -2, y = 6, layers = 1)
                part_layout.add(part = 20, hint = "bottom-left end, two layers", x = 0, y = 6, layers = 1, decor = true)
                part_layout.add(part = 21, hint = "top-right end", x = -6, y = -8)
                part_layout.add(part = 22, hint = "top-right end", x = -4, y = -8)
                part_layout.add(part = 23, hint = "top-right end", x = -2, y = -8)
                part_layout.add(part = 24, hint = "top-right end", x = 0, y = -8)
                part_layout.add(part = 25, hint = "top-right end, two layers", x = -6, y = -6, layers = 1, decor = true)
                part_layout.add(part = 26, hint = "inner, two layers", x = -6, y = -4, layers = 1, decor = true)
                part_layout.add(part = 27, hint = "inner, two layers", x = -6, y = -2, layers = 1, decor = true)
                part_layout.add(part = 28, hint = "inner, two layers", x = -6, y = 0, layers = 1, decor = true)
                part_layout.add(part = 29, hint = "inner, two layers", x = -6, y = 2, layers = 1, decor = true)
                part_layout.add(part = 30, hint = "inner, two layers", x = -6, y = 4, layers = 1, decor = true)
                part_layout.add(part = 31, hint = "bottom-left end, two layers", x = -6, y = 6, layers = 1, decor = true)
                part_layout.add(part = 32, hint = "bottom-left end", x = -6, y = 8)
                part_layout.add(part = 33, hint = "bottom-left end", x = -4, y = 8)
                part_layout.add(part = 34, hint = "bottom-left end", x = -2, y = 8)
                part_layout.add(part = 35, hint = "bottom-left end", x = 0, y = 8)

                construction.phases.architect_phase(id = 0, architects = 1)
                construction.phases.architect_phase(id = 1, architects = 1)
                construction.phases.brick_phase(id = 2, blocks = 62, clay = 0)
                construction.phases.brick_phase(id = 3, blocks = 62, clay = 6800)
                construction.phases.brick_phase(id = 4, blocks = 62, clay = 5600)
                construction.phases.brick_phase(id = 5, blocks = 62, clay = 4000)
                construction.phases.brick_phase(id = 6, blocks = 62, clay = 2800)
                construction.phases.brick_phase(id = 7, blocks = 63, clay = 1400)
                construction.phases.architect_phase(id = 8, architects = 0)

                config_north.add(part_type = BuildingType.large_mastaba, offset = (-1, -1), base = true)
                config_north.add_row(BuildingType.large_mastaba, 0, [2, 4])
                config_north.add_row(BuildingType.large_mastaba_side, 0, [6])
                config_north.add_row(BuildingType.large_mastaba_wall, 2, [0, 2, 4, 6])
                config_north.add_row(BuildingType.large_mastaba_wall, 4, [0, 2, 4, 6])
                config_north.add_row(BuildingType.large_mastaba_wall, 6, [0, 2, 4, 6])
                config_north.add_row(BuildingType.large_mastaba_entrance, 8, [6])
                config_north.add_row(BuildingType.large_mastaba_wall, 8, [0, 2, 4])
                config_north.add_row(BuildingType.large_mastaba_wall, 10, [0, 2, 4, 6])
                config_north.add_row(BuildingType.large_mastaba_side, 12, [0, 2, 4, 6])
                config_north.add_row(BuildingType.large_mastaba_side, 14, [0, 2, 4, 6])
                config_north.add_row(BuildingType.large_mastaba_side, 16, [0, 2, 4, 6])

                config_east.add_row(BuildingType.large_mastaba, 0, [-2, -4, -6])
                config_east.add(part_type = BuildingType.large_mastaba, offset = (-1, -1), base = true)
                config_east.add_row(BuildingType.large_mastaba_wall, 2, [0, -2, -4, -6])
                config_east.add_row(BuildingType.large_mastaba_wall, 4, [0, -2, -4, -6])
                config_east.add_row(BuildingType.large_mastaba_wall, 6, [0, -2, -4, -6])
                config_east.add_row(BuildingType.large_mastaba_entrance, 8, [0])
                config_east.add_row(BuildingType.large_mastaba_wall, 8, [-2, -4, -6])
                config_east.add_row(BuildingType.large_mastaba_wall, 10, [0, -2, -4, -6])
                config_east.add_row(BuildingType.large_mastaba_side, 12, [0, -2, -4, -6])
                config_east.add_row(BuildingType.large_mastaba_side, 14, [0, -2, -4, -6])
                config_east.add_row(BuildingType.large_mastaba_side, 16, [0, -2, -4, -6])

                config_south.add_row(BuildingType.large_mastaba, -16, [-6])
                config_south.add_row(BuildingType.large_mastaba_side, -16, [-4, -2, 0])
                config_south.add_row(BuildingType.large_mastaba_wall, -14, [0, -2, -4, -6])
                config_south.add_row(BuildingType.large_mastaba_wall, -12, [0, -2, -4, -6])
                config_south.add_row(BuildingType.large_mastaba_wall, -10, [0, -2, -4, -6])
                config_south.add_row(BuildingType.large_mastaba_entrance, -8, [0])
                config_south.add_row(BuildingType.large_mastaba_wall, -8, [-2, -4, -6])
                config_south.add_row(BuildingType.large_mastaba_wall, -6, [0, -2, -4, -6])
                config_south.add_row(BuildingType.large_mastaba_wall, -4, [0, -2, -4, -6])
                config_south.add_row(BuildingType.large_mastaba_wall, -2, [0, -2, -4, -6])
                config_south.add_row(BuildingType.large_mastaba_side, 0, [-2, -4, -6])
                config_south.add(part_type = BuildingType.large_mastaba, offset = (-1, -1), base = true)

                config_west.add_row(BuildingType.large_mastaba, -16, [0])
                config_west.add_row(BuildingType.large_mastaba_side, -16, [2, 4, 6])
                config_west.add_row(BuildingType.large_mastaba_wall, -14, [0, 2, 4, 6])
                config_west.add_row(BuildingType.large_mastaba_wall, -12, [0, 2, 4, 6])
                config_west.add_row(BuildingType.large_mastaba_wall, -10, [0, 2, 4, 6])
                config_west.add_row(BuildingType.large_mastaba_entrance, -8, [6])
                config_west.add_row(BuildingType.large_mastaba_wall, -8, [4, 2, 0])
                config_west.add_row(BuildingType.large_mastaba_wall, -6, [0, 2, 4, 6])
                config_west.add_row(BuildingType.large_mastaba_wall, -4, [0, 2, 4, 6])
                config_west.add_row(BuildingType.large_mastaba_wall, -2, [0, 2, 4, 6])
                config_west.add_row(BuildingType.large_mastaba_side, 0, [2, 4, 6])
                config_west.add(part_type = BuildingType.large_mastaba, offset = (-1, -1), base = true)
            }
        }
    }
}
