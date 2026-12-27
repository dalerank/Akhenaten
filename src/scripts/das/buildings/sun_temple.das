module sun_temple

require monument

struct Config {
    views : int = 4
}

let settings = Config()

function per_view(choices : array<tuple<int; int>>) : array<int2> {
    var slots : array<int2>
    for (choice in choices) {
        slots.push(int2(choice._0, choice._1))
    }
    while (length(slots) < settings.views) {
        slots.push(int2(-1, 0))
    }
    return <- slots
}

[building(type=sun_temple)]
struct SunTemple : Monument {
    function config(var p : building_static_params) {
        self.monument_config(p, "message_building_sun_temple")
        self.add_art(p)
        p {
            building_size = 5
            cost = (4000, 5000, 6500, 9000, 13000)
            info_title_id = "#building_sun_temple"
            guild_worker_terrain = TerrainUsage.any

            sun_temple {
                work_units = 213
                material_total = 38000
                material_per_load = 100
                leveled = "stake"
                unbuilt = "path_b"
                anim_offset = (145, 94)
                temple_images = ["sa", "sb", "sc"]
                temple_image_stages = [9, 13]
                extra_images = [
                    "hall1", "hall2", "wall_a", "wall_b", "wall_c", "wall_d",
                    "wall_e", "wall_f", "path1", "path2", "path_b", "path_c",
                    "complex"
                ]
                worker_images.add_worker_images()

                placement_resources.add(resource = Resource.sandstone, count = 220)

                spots.add(stage = 0, figure = FigureType.carpenter, work = 260, script = "stage_0_carpenter")
                spots.add(stage = 1, figure = FigureType.carpenter, work = 260, script = "stage_1_carpenter")
                spots.add(stage = 2, figure = FigureType.carpenter, work = 450, script = "stage_2_carpenter")
                spots.add(stage = 3, figure = FigureType.carpenter, work = 450, script = "stage_3_carpenter")
                spots.add(stage = 4, figure = FigureType.stonemason, work = 360, script = "stage_4_stonemason")
                spots.add(stage = 5, figure = FigureType.carpenter, work = 520, script = "stage_5_carpenter")
                spots.add(stage = 6, figure = FigureType.stonemason, work = 360, script = "stage_6_stonemason")
                spots.add(stage = 7, figure = FigureType.carpenter, work = 520, script = "stage_7_carpenter")
                spots.add(stage = 8, figure = FigureType.stonemason, work = 300, script = "stage_8_stonemason")
                spots.add(stage = 9, figure = FigureType.carpenter, work = 290, script = "stage_9_carpenter")
                spots.add(stage = 10, figure = FigureType.stonemason, work = 270, script = "stage_10_stonemason")
                spots.add(stage = 11, figure = FigureType.carpenter, work = 310, script = "stage_11_carpenter")
                spots.add(stage = 12, figure = FigureType.stonemason, work = 380, script = "stage_12_stonemason")
            }
        }
        self.add_parts(p)
        self.stage_0_carpenter(p)
        self.stage_1_carpenter(p)
        self.stage_2_carpenter(p)
        self.stage_3_carpenter(p)
        self.stage_4_stonemason(p)
        self.stage_5_carpenter(p)
        self.stage_6_stonemason(p)
        self.stage_7_carpenter(p)
        self.stage_8_stonemason(p)
        self.stage_9_carpenter(p)
        self.stage_10_stonemason(p)
        self.stage_11_carpenter(p)
        self.stage_12_stonemason(p)
    }

    function add_art(var p : building_static_params) {
        p {
            animations {
                Anim sa1 { pack = Pack.sun_temple_1; id = 1 }
                Anim sa2 { pack = Pack.sun_temple_1; id = 2 }
                Anim sb1 { pack = Pack.sun_temple_2; id = 1 }
                Anim sb2 { pack = Pack.sun_temple_2; id = 2 }
                Anim sc1 { pack = Pack.sun_temple_3; id = 1 }
                Anim sc2 { pack = Pack.sun_temple_3; id = 2 }
                Anim preview { pack = Pack.sun_temple_1; id = 1 }
                Anim hall1 { pack = Pack.sun_temple_extra; id = 1 }
                Anim hall2 { pack = Pack.sun_temple_extra; id = 2 }
                Anim wall_a { pack = Pack.sun_temple_extra; id = 3 }
                Anim wall_b { pack = Pack.sun_temple_extra; id = 4 }
                Anim wall_c { pack = Pack.sun_temple_extra; id = 5 }
                Anim wall_d { pack = Pack.sun_temple_extra; id = 6 }
                Anim wall_e { pack = Pack.sun_temple_extra; id = 7 }
                Anim wall_f { pack = Pack.sun_temple_extra; id = 8 }
                Anim path1 { pack = Pack.sun_temple_extra; id = 9 }
                Anim path2 { pack = Pack.sun_temple_extra; id = 10 }
                Anim path_b { pack = Pack.sun_temple_extra; id = 11 }
                Anim path_c { pack = Pack.sun_temple_extra; id = 12 }
                Anim complex { pack = Pack.sun_temple_extra; id = 13 }
                Anim stake { pack = Pack.sun_temple_extra; id = 14 }
                Anim ornament { pack = Pack.sun_temple_extra; id = 15 }
            }
        }
    }

    function add_parts(var p : building_static_params) {
        p {
            sun_temple {
                parts.add(name = "main_temple", offset = (-3, -8), size = 5, kind = SunTemplePartKind.temple)
                parts.add(name = "forecourt", offset = (0, 0), size = 2, kind = SunTemplePartKind.forecourt)
                parts.add(name = "enclosure_edge_0", offset = (-1, 0), size = 1, kind = SunTemplePartKind.enclosure_edge)
                parts.add(name = "enclosure_edge_1", offset = (2, 0), size = 1, kind = SunTemplePartKind.enclosure_edge)
                parts.add(name = "enclosure_edge_2", offset = (-2, 0), size = 1, kind = SunTemplePartKind.enclosure_edge)
                parts.add(name = "enclosure_edge_3", offset = (3, 0), size = 1, kind = SunTemplePartKind.enclosure_edge)
                parts.add(name = "enclosure_edge_4", offset = (-3, 0), size = 1, kind = SunTemplePartKind.enclosure_edge)
                parts.add(name = "enclosure_edge_5", offset = (-4, 0), size = 1, kind = SunTemplePartKind.enclosure_edge)
                parts.add(name = "enclosure_edge_6", offset = (-5, 0), size = 1, kind = SunTemplePartKind.enclosure_edge)
                parts.add(name = "enclosure_corner_ne_0", offset = (4, 0), size = 1, kind = SunTemplePartKind.enclosure_corner_ne)
                parts.add(name = "enclosure_corner_nw_0", offset = (-6, 0), size = 1, kind = SunTemplePartKind.enclosure_corner_nw)
                parts.add(name = "enclosure_side_0", offset = (4, -1), size = 1, kind = SunTemplePartKind.enclosure_side)
                parts.add(name = "enclosure_side_1", offset = (-6, -1), size = 1, kind = SunTemplePartKind.enclosure_side)
                parts.add(name = "enclosure_side_2", offset = (4, -2), size = 1, kind = SunTemplePartKind.enclosure_side)
                parts.add(name = "enclosure_side_3", offset = (-6, -2), size = 1, kind = SunTemplePartKind.enclosure_side)
                parts.add(name = "enclosure_side_4", offset = (4, -3), size = 1, kind = SunTemplePartKind.enclosure_side)
                parts.add(name = "enclosure_side_5", offset = (-6, -3), size = 1, kind = SunTemplePartKind.enclosure_side)
                parts.add(name = "enclosure_side_6", offset = (4, -4), size = 1, kind = SunTemplePartKind.enclosure_side)
                parts.add(name = "enclosure_side_7", offset = (-6, -4), size = 1, kind = SunTemplePartKind.enclosure_side)
                parts.add(name = "enclosure_side_8", offset = (4, -5), size = 1, kind = SunTemplePartKind.enclosure_side)
                parts.add(name = "enclosure_side_9", offset = (-6, -5), size = 1, kind = SunTemplePartKind.enclosure_side)
                parts.add(name = "enclosure_side_10", offset = (4, -6), size = 1, kind = SunTemplePartKind.enclosure_side)
                parts.add(name = "enclosure_side_11", offset = (-6, -6), size = 1, kind = SunTemplePartKind.enclosure_side)
                parts.add(name = "enclosure_side_12", offset = (4, -7), size = 1, kind = SunTemplePartKind.enclosure_side)
                parts.add(name = "enclosure_side_13", offset = (-6, -7), size = 1, kind = SunTemplePartKind.enclosure_side)
                parts.add(name = "enclosure_side_14", offset = (4, -8), size = 1, kind = SunTemplePartKind.enclosure_side)
                parts.add(name = "enclosure_side_15", offset = (-6, -8), size = 1, kind = SunTemplePartKind.enclosure_side)
                parts.add(name = "enclosure_corner_se_0", offset = (4, -9), size = 1, kind = SunTemplePartKind.enclosure_corner_se)
                parts.add(name = "enclosure_corner_sw_0", offset = (-6, -9), size = 1, kind = SunTemplePartKind.enclosure_corner_sw)
                parts.add(name = "enclosure_edge_7", offset = (3, -9), size = 1, kind = SunTemplePartKind.enclosure_edge)
                parts.add(name = "enclosure_edge_8", offset = (-5, -9), size = 1, kind = SunTemplePartKind.enclosure_edge)
                parts.add(name = "enclosure_edge_9", offset = (2, -9), size = 1, kind = SunTemplePartKind.enclosure_edge)
                parts.add(name = "enclosure_edge_10", offset = (-4, -9), size = 1, kind = SunTemplePartKind.enclosure_edge)
                parts.add(name = "enclosure_edge_11", offset = (1, -9), size = 1, kind = SunTemplePartKind.enclosure_edge)
                parts.add(name = "enclosure_edge_12", offset = (-3, -9), size = 1, kind = SunTemplePartKind.enclosure_edge)
                parts.add(name = "enclosure_edge_13", offset = (0, -9), size = 1, kind = SunTemplePartKind.enclosure_edge)
                parts.add(name = "enclosure_edge_14", offset = (-2, -9), size = 1, kind = SunTemplePartKind.enclosure_edge)
                parts.add(name = "enclosure_edge_15", offset = (-1, -9), size = 1, kind = SunTemplePartKind.enclosure_edge)
                parts.add(name = "courtyard_column_0", offset = (-4, -8), size = 1, kind = SunTemplePartKind.courtyard_column)
                parts.add(name = "courtyard_column_1", offset = (-4, -6), size = 1, kind = SunTemplePartKind.courtyard_column)
                parts.add(name = "courtyard_column_2", offset = (-4, -4), size = 1, kind = SunTemplePartKind.courtyard_column)
                parts.add(name = "courtyard_column_3", offset = (2, -8), size = 1, kind = SunTemplePartKind.courtyard_column)
                parts.add(name = "courtyard_column_4", offset = (2, -6), size = 1, kind = SunTemplePartKind.courtyard_column)
                parts.add(name = "courtyard_column_5", offset = (2, -4), size = 1, kind = SunTemplePartKind.courtyard_column)
                parts.add(name = "courtyard_0", offset = (-5, -8), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_1", offset = (-5, -7), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_pillar_0", offset = (-4, -7), size = 1, kind = SunTemplePartKind.courtyard_pillar)
                parts.add(name = "courtyard_2", offset = (3, -8), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_3", offset = (3, -7), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_pillar_1", offset = (2, -7), size = 1, kind = SunTemplePartKind.courtyard_pillar)
                parts.add(name = "courtyard_4", offset = (-5, -6), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_5", offset = (-5, -5), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_pillar_2", offset = (-4, -5), size = 1, kind = SunTemplePartKind.courtyard_pillar)
                parts.add(name = "courtyard_6", offset = (3, -6), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_7", offset = (3, -5), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_pillar_3", offset = (2, -5), size = 1, kind = SunTemplePartKind.courtyard_pillar)
                parts.add(name = "courtyard_8", offset = (-5, -4), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_9", offset = (-5, -3), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_10", offset = (-4, -3), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_11", offset = (3, -4), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_12", offset = (3, -3), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_13", offset = (2, -3), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_14", offset = (-3, -3), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_15", offset = (-2, -3), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_16", offset = (-1, -3), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_17", offset = (0, -3), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_18", offset = (-5, -2), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_19", offset = (-4, -2), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_20", offset = (-3, -2), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_21", offset = (-2, -2), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_22", offset = (-1, -2), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_23", offset = (0, -2), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_24", offset = (2, -2), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_25", offset = (3, -2), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_26", offset = (3, -1), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_27", offset = (2, -1), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_28", offset = (-5, -1), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_29", offset = (-4, -1), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_30", offset = (-3, -1), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_31", offset = (-2, -1), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_32", offset = (-1, -1), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "courtyard_33", offset = (0, -1), size = 1, kind = SunTemplePartKind.courtyard)
                parts.add(name = "path_0", offset = (1, -3), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "path_1", offset = (1, -2), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "path_2", offset = (1, -1), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "path_3", offset = (0, 2), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "path_4", offset = (1, 2), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "path_5", offset = (0, 3), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "path_6", offset = (1, 3), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "path_7", offset = (0, 4), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "path_8", offset = (1, 4), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "path_9", offset = (0, 5), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "path_10", offset = (1, 5), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "path_11", offset = (0, 6), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "path_12", offset = (1, 6), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "path_13", offset = (0, 7), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "path_14", offset = (1, 7), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "path_15", offset = (0, 8), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "path_16", offset = (1, 8), size = 1, kind = SunTemplePartKind.path)
                parts.add(name = "hall", offset = (-1, 9), size = 3, kind = SunTemplePartKind.hall)
            }
        }
    }

    function stage_0_carpenter(var p : building_static_params) {
        var script & = unsafe(p.sun_temple().anim_scripts.add("stage_0_carpenter", unmirrored = true, entry = per_view([(0, 0), (1, 0), (2, 0), (3, 0)])))
        script {
            sequences.add(from = (-67, -34), to = (-67, -34), anim = "carpenter_work_2", frames = 30, next = per_view([(2, 0), (8, 0), (4, 0), (2, 0)]))
            sequences.add(from = (-88, -44), to = (-88, -44), anim = "carpenter_work_2", frames = 30, next = per_view([(3, 0), (9, 0), (5, 0), (3, 0)]))
            sequences.add(from = (-67, -34), to = (-88, -44), anim = "carpenter_work", frames = 30, next = per_view([(1, 0), (9, 0), (5, 0), (7, 0)]))
            sequences.add(from = (-88, -44), to = (-67, -34), anim = "carpenter_work", frames = 30, next = per_view([(0, 0), (8, 0), (4, 0), (6, 0)]))
            sequences.add(from = (-67, -34), to = (-88, -44), anim = "carpenter_walk", frames = 20, next = per_view([(1, 0), (3, 0), (9, 0), (7, 0)]))
            sequences.add(from = (-88, -44), to = (-67, -34), anim = "carpenter_walk", frames = 20, next = per_view([(0, 0), (2, 0), (8, 0), (6, 0)]))
            sequences.add(from = (-88, -44), to = (-88, -44), anim = "carpenter_stand", frames = 20, next = per_view([(8, 0), (0, 0), (2, 0), (4, 0)]))
            sequences.add(from = (-67, -34), to = (-67, -34), anim = "carpenter_stand", frames = 20, next = per_view([(9, 0), (1, 0), (3, 0), (5, 0)]))
            sequences.add(from = (-67, -34), to = (-41, -113), anim = "carpenter_climb_up", frames = 40, next = per_view([(10, 0)]), back = per_view([(0, 0), (6, 0), (4, 0), (2, 0)]))
            sequences.add(from = (-88, -44), to = (-61, -123), anim = "carpenter_climb_up", frames = 40, next = per_view([(11, 0)]), back = per_view([(1, 0), (7, 0), (5, 0), (3, 0)]))
            sequences.add(from = (-85, -107), to = (-41, -113), anim = "carpenter_walk", frames = 20, next = per_view([(12, 0), (8, 1), (12, 0), (13, 0)]))
            sequences.add(from = (-41, -113), to = (-67, -34), anim = "carpenter_slide_down", frames = 15, next = per_view([(12, 1), (9, 1), (12, 1), (14, 0)]))
            sequences.add(from = (-61, -123), to = (-88, -44), anim = "carpenter_slide_down", frames = 15, next = per_view([(11, 0), (11, 0), (9, 1), (14, 0)]), back = per_view([(10, 0), (10, 0), (8, 1), (13, 0)]))
            sequences.add(from = (-88, -44), to = (-88, -44), anim = "carpenter_slide_down_end", frames = 40, next = per_view([(15, 0)]))
            sequences.add(from = (-67, -34), to = (-67, -34), anim = "carpenter_slide_down_end", frames = 40, next = per_view([(16, 0)]))
        }
    }

    function stage_1_carpenter(var p : building_static_params) {
        var script & = unsafe(p.sun_temple().anim_scripts.add("stage_1_carpenter", unmirrored = true, entry = per_view([(0, 0), (1, 0), (2, 0), (3, 0)])))
        script {
            sequences.add(from = (65, -33), to = (65, -33), anim = "carpenter_work_2", frames = 30, next = per_view([(2, 0), (8, 0), (4, 0), (2, 0)]))
            sequences.add(from = (87, -44), to = (87, -44), anim = "carpenter_work_2", frames = 30, next = per_view([(3, 0), (9, 0), (5, 0), (3, 0)]))
            sequences.add(from = (65, -33), to = (87, -44), anim = "carpenter_work", frames = 30, next = per_view([(1, 0), (9, 0), (5, 0), (7, 0)]))
            sequences.add(from = (87, -44), to = (65, -33), anim = "carpenter_work", frames = 30, next = per_view([(0, 0), (8, 0), (4, 0), (6, 0)]))
            sequences.add(from = (65, -33), to = (87, -44), anim = "carpenter_walk", frames = 20, next = per_view([(1, 0), (3, 0), (9, 0), (7, 0)]))
            sequences.add(from = (87, -44), to = (65, -33), anim = "carpenter_walk", frames = 20, next = per_view([(0, 0), (2, 0), (8, 0), (6, 0)]))
            sequences.add(from = (87, -44), to = (87, -44), anim = "carpenter_stand", frames = 20, next = per_view([(8, 0), (0, 0), (2, 0), (4, 0)]))
            sequences.add(from = (65, -33), to = (65, -33), anim = "carpenter_stand", frames = 20, next = per_view([(9, 0), (1, 0), (3, 0), (5, 0)]))
            sequences.add(from = (65, -33), to = (46, -115), anim = "carpenter_climb_up", frames = 40, next = per_view([(10, 0)]), back = per_view([(0, 0), (6, 0), (4, 0), (2, 0)]))
            sequences.add(from = (87, -44), to = (64, -122), anim = "carpenter_climb_up", frames = 40, next = per_view([(11, 0)]), back = per_view([(1, 0), (7, 0), (5, 0), (3, 0)]))
            sequences.add(from = (46, -115), to = (64, -122), anim = "carpenter_walk", frames = 30, next = per_view([(12, 0), (8, 1), (12, 0), (13, 0)]))
            sequences.add(from = (46, -115), to = (65, -33), anim = "carpenter_slide_down", frames = 15, next = per_view([(12, 1), (9, 1), (12, 1), (14, 0)]))
            sequences.add(from = (64, -122), to = (87, -44), anim = "carpenter_slide_down", frames = 15, next = per_view([(11, 0), (11, 0), (9, 1), (14, 0)]), back = per_view([(10, 0), (10, 0), (8, 1), (13, 0)]))
            sequences.add(from = (87, -44), to = (87, -44), anim = "carpenter_slide_down_end", frames = 40, next = per_view([(15, 0)]))
            sequences.add(from = (65, -33), to = (65, -33), anim = "carpenter_slide_down_end", frames = 40, next = per_view([(16, 0)]))
        }
    }

    function stage_2_carpenter(var p : building_static_params) {
        var script & = unsafe(p.sun_temple().anim_scripts.add("stage_2_carpenter", unmirrored = true, entry = per_view([(0, 0), (1, 0), (2, 0), (3, 0)])))
        script {
            sequences.add(from = (-41, -113), to = (-41, -113), anim = "carpenter_work_2", frames = 30, next = per_view([(2, 0), (8, 0), (4, 0), (2, 0)]))
            sequences.add(from = (-85, -107), to = (-85, -107), anim = "carpenter_work_2", frames = 30, next = per_view([(3, 0), (9, 0), (5, 0), (3, 0)]))
            sequences.add(from = (-41, -113), to = (-85, -107), anim = "carpenter_work", frames = 30, next = per_view([(1, 0), (9, 0), (5, 0), (7, 0)]))
            sequences.add(from = (-85, -107), to = (-41, -113), anim = "carpenter_work", frames = 30, next = per_view([(0, 0), (8, 0), (4, 0), (6, 0)]))
            sequences.add(from = (-41, -113), to = (-85, -107), anim = "carpenter_walk", frames = 20, next = per_view([(1, 0), (3, 0), (9, 0), (7, 0)]))
            sequences.add(from = (-85, -107), to = (-41, -113), anim = "carpenter_walk", frames = 20, next = per_view([(0, 0), (2, 0), (8, 0), (6, 0)]))
            sequences.add(from = (-85, -107), to = (-85, -107), anim = "carpenter_stand", frames = 20, next = per_view([(8, 0), (0, 0), (2, 0), (4, 0)]))
            sequences.add(from = (-41, -113), to = (-41, -113), anim = "carpenter_stand", frames = 20, next = per_view([(9, 0), (1, 0), (3, 0), (5, 0)]))
            sequences.add(from = (-41, -113), to = (-32, -177), anim = "carpenter_climb_up", frames = 40, next = per_view([(10, 0)]), back = per_view([(0, 0), (6, 0), (4, 0), (2, 0)]))
            sequences.add(from = (-85, -107), to = (-46, -183), anim = "carpenter_climb_up", frames = 40, next = per_view([(11, 0)]), back = per_view([(1, 0), (7, 0), (5, 0), (3, 0)]))
            sequences.add(from = (-62, -175), to = (-32, -177), anim = "carpenter_climb_up", frames = 30, next = per_view([(12, 0), (8, 1), (12, 0), (13, 0)]))
            sequences.add(from = (-32, -177), to = (-67, -34), anim = "carpenter_slide_down", frames = 25, next = per_view([(12, 1), (9, 1), (12, 1), (14, 0)]))
            sequences.add(from = (-46, -183), to = (-88, -44), anim = "carpenter_slide_down", frames = 25, next = per_view([(11, 0), (11, 0), (9, 1), (14, 0)]), back = per_view([(10, 0), (10, 0), (8, 1), (13, 0)]))
            sequences.add(from = (-88, -44), to = (-88, -44), anim = "carpenter_slide_down_end", frames = 40, next = per_view([(15, 0)]))
            sequences.add(from = (-67, -34), to = (-67, -34), anim = "carpenter_slide_down_end", frames = 40, next = per_view([(16, 0)]))
            sequences.add(from = (-67, -34), to = (-41, -113), anim = "carpenter_climb_up", frames = 20, next = per_view([(17, 0)]))
        }
    }

    function stage_3_carpenter(var p : building_static_params) {
        var script & = unsafe(p.sun_temple().anim_scripts.add("stage_3_carpenter", unmirrored = true, entry = per_view([(0, 0), (1, 0), (2, 0), (3, 0)])))
        script {
            sequences.add(from = (46, -115), to = (46, -115), anim = "carpenter_work_2", frames = 30, next = per_view([(2, 0), (8, 0), (4, 0), (2, 0)]))
            sequences.add(from = (85, -109), to = (85, -109), anim = "carpenter_work_2", frames = 30, next = per_view([(3, 0), (9, 0), (5, 0), (3, 0)]))
            sequences.add(from = (46, -115), to = (85, -109), anim = "carpenter_work", frames = 30, next = per_view([(1, 0), (9, 0), (5, 0), (7, 0)]))
            sequences.add(from = (85, -109), to = (46, -115), anim = "carpenter_work", frames = 30, next = per_view([(0, 0), (8, 0), (4, 0), (6, 0)]))
            sequences.add(from = (46, -115), to = (85, -109), anim = "carpenter_walk", frames = 20, next = per_view([(1, 0), (3, 0), (9, 0), (7, 0)]))
            sequences.add(from = (85, -109), to = (46, -115), anim = "carpenter_walk", frames = 20, next = per_view([(0, 0), (2, 0), (8, 0), (6, 0)]))
            sequences.add(from = (85, -109), to = (85, -109), anim = "carpenter_stand", frames = 20, next = per_view([(8, 0), (0, 0), (2, 0), (4, 0)]))
            sequences.add(from = (46, -115), to = (46, -115), anim = "carpenter_stand", frames = 20, next = per_view([(9, 0), (1, 0), (3, 0), (5, 0)]))
            sequences.add(from = (46, -115), to = (37, -181), anim = "carpenter_climb_up", frames = 40, next = per_view([(10, 0)]), back = per_view([(0, 0), (6, 0), (4, 0), (2, 0)]))
            sequences.add(from = (85, -109), to = (50, -187), anim = "carpenter_climb_up", frames = 40, next = per_view([(11, 0)]), back = per_view([(1, 0), (7, 0), (5, 0), (3, 0)]))
            sequences.add(from = (37, -181), to = (50, -187), anim = "carpenter_climb_up", frames = 30, next = per_view([(12, 0), (8, 1), (12, 0), (13, 0)]))
            sequences.add(from = (37, -181), to = (65, -33), anim = "carpenter_slide_down", frames = 25, next = per_view([(12, 1), (9, 1), (12, 1), (14, 0)]))
            sequences.add(from = (50, -187), to = (87, -44), anim = "carpenter_slide_down", frames = 25, next = per_view([(11, 0), (11, 0), (9, 1), (14, 0)]), back = per_view([(10, 0), (10, 0), (8, 1), (13, 0)]))
            sequences.add(from = (87, -44), to = (87, -44), anim = "carpenter_slide_down_end", frames = 40, next = per_view([(15, 0)]))
            sequences.add(from = (65, -33), to = (65, -33), anim = "carpenter_slide_down_end", frames = 40, next = per_view([(16, 0)]))
            sequences.add(from = (65, -33), to = (46, -115), anim = "carpenter_climb_up", frames = 20, next = per_view([(17, 0)]))
        }
    }

    function stage_4_stonemason(var p : building_static_params) {
        var script & = unsafe(p.sun_temple().anim_scripts.add("stage_4_stonemason", unmirrored = true, entry = per_view([(14, 0)])))
        script {
            sequences.add(from = (37, -181), to = (37, -181), anim = "stonemason_work", frames = 30, next = per_view([(2, 0), (4, 0), (6, 0), (8, 0)]))
            sequences.add(from = (50, -187), to = (50, -187), anim = "stonemason_work", frames = 30, next = per_view([(3, 0), (5, 0), (7, 0), (9, 0)]))
            sequences.add(from = (37, -181), to = (50, -187), anim = "stonemason_work", frames = 30, next = per_view([(5, 0), (7, 0), (9, 0), (11, 0)]))
            sequences.add(from = (50, -187), to = (37, -181), anim = "stonemason_work", frames = 30, next = per_view([(4, 0), (6, 0), (8, 0), (10, 0)]))
            sequences.add(from = (37, -181), to = (37, -181), anim = "stonemason_work_2", frames = 30, next = per_view([(6, 0), (8, 0), (10, 0), (12, 0)]))
            sequences.add(from = (50, -187), to = (50, -187), anim = "stonemason_work_2", frames = 30, next = per_view([(7, 0), (9, 0), (11, 0), (1, 0)]))
            sequences.add(from = (37, -181), to = (50, -187), anim = "stonemason_work_2", frames = 30, next = per_view([(9, 0), (1, 0), (3, 0), (5, 0)]))
            sequences.add(from = (50, -187), to = (37, -181), anim = "stonemason_work_2", frames = 30, next = per_view([(8, 0), (10, 0), (0, 0), (2, 0)]))
            sequences.add(from = (37, -181), to = (50, -187), anim = "stonemason_walk", frames = 20, next = per_view([(11, 0), (1, 0), (3, 0), (5, 0)]))
            sequences.add(from = (50, -187), to = (37, -181), anim = "stonemason_walk", frames = 20, next = per_view([(10, 0), (0, 0), (2, 0), (4, 0)]))
            sequences.add(from = (37, -181), to = (37, -181), anim = "stonemason_block", frames = 20, next = per_view([(12, 0), (2, 0), (4, 0), (6, 0)]))
            sequences.add(from = (50, -187), to = (50, -187), anim = "stonemason_block", frames = 20, next = per_view([(0, 0), (3, 0), (5, 0), (7, 0)]))
            sequences.add(from = (37, -181), to = (65, -33), anim = "stonemason_slide_down", frames = 25)
            sequences.add(from = (65, -33), to = (65, -33), anim = "stonemason_slide_down_end", frames = 40)
            sequences.add(from = (65, -33), to = (37, -181), anim = "stonemason_climb_up", frames = 40, next = per_view([(0, 0), (2, 0), (4, 0), (6, 0)]))
        }
    }

    function stage_5_carpenter(var p : building_static_params) {
        var script & = unsafe(p.sun_temple().anim_scripts.add("stage_5_carpenter", unmirrored = true, entry = per_view([(18, 0)])))
        script {
            sequences.add(from = (37, -181), to = (37, -181), anim = "carpenter_work", frames = 30, next = per_view([(4, 0), (10, 0), (4, 0)]))
            sequences.add(from = (50, -187), to = (50, -187), anim = "carpenter_work", frames = 30, next = per_view([(5, 0), (11, 0), (5, 0)]))
            sequences.add(from = (66, -179), to = (66, -179), anim = "carpenter_work", frames = 30, next = per_view([(6, 0), (12, 0), (6, 0), (9, 1)]))
            sequences.add(from = (49, -173), to = (49, -173), anim = "carpenter_work", frames = 30, next = per_view([(7, 0), (13, 0), (7, 0), (8, 0)]))
            sequences.add(from = (37, -181), to = (50, -187), anim = "carpenter_walk", frames = 20, next = per_view([(1, 0), (1, 0), (11, 0), (8, 1)]))
            sequences.add(from = (50, -187), to = (66, -179), anim = "carpenter_walk", frames = 20, next = per_view([(2, 0), (2, 0), (12, 0), (15, 0)]))
            sequences.add(from = (66, -179), to = (49, -173), anim = "carpenter_walk", frames = 20, next = per_view([(3, 0), (3, 0), (13, 0), (14, 0)]))
            sequences.add(from = (49, -173), to = (37, -181), anim = "carpenter_walk", frames = 20, next = per_view([(0, 0), (0, 0), (10, 0), (9, 0)]), back = per_view([(3, 0)]))
            sequences.add(from = (49, -173), to = (50, -187), anim = "carpenter_walk", frames = 20, next = per_view([(1, 0)]), back = per_view([(3, 0)]))
            sequences.add(from = (37, -181), to = (66, -179), anim = "carpenter_walk", frames = 20, next = per_view([(2, 0)]), back = per_view([(0, 0)]))
            sequences.add(from = (37, -181), to = (37, -181), anim = "carpenter_stand", frames = 20, next = per_view([(4, 0), (9, 0), (0, 0)]))
            sequences.add(from = (50, -187), to = (50, -187), anim = "carpenter_stand", frames = 20, next = per_view([(5, 0), (8, 1), (1, 0)]))
            sequences.add(from = (66, -179), to = (66, -179), anim = "carpenter_stand", frames = 20, next = per_view([(6, 0), (9, 1), (2, 0)]))
            sequences.add(from = (49, -173), to = (49, -173), anim = "carpenter_stand", frames = 20, next = per_view([(7, 0), (8, 0), (3, 0)]))
            sequences.add(from = (49, -173), to = (65, -33), anim = "carpenter_slide_down", frames = 25, next = per_view([(16, 0)]))
            sequences.add(from = (50, -187), to = (87, -44), anim = "carpenter_slide_down", frames = 25, next = per_view([(17, 0)]))
            sequences.add(from = (65, -33), to = (65, -33), anim = "carpenter_slide_down_end", frames = 40, next = per_view([(18, 0)]))
            sequences.add(from = (87, -44), to = (87, -44), anim = "carpenter_slide_down_end", frames = 40)
            sequences.add(from = (65, -33), to = (37, -181), anim = "carpenter_climb_up", frames = 40, next = per_view([(0, 0), (4, 0), (9, 0), (7, 1)]))
        }
    }

    function stage_6_stonemason(var p : building_static_params) {
        var script & = unsafe(p.sun_temple().anim_scripts.add("stage_6_stonemason", unmirrored = true, entry = per_view([(14, 0)])))
        script {
            sequences.add(from = (-32, -177), to = (-32, -177), anim = "stonemason_work", frames = 30, next = per_view([(2, 0), (4, 0), (6, 0), (8, 0)]))
            sequences.add(from = (-46, -183), to = (-46, -183), anim = "stonemason_work", frames = 30, next = per_view([(3, 0), (5, 0), (7, 0), (9, 0)]))
            sequences.add(from = (-32, -177), to = (-46, -183), anim = "stonemason_work", frames = 30, next = per_view([(5, 0), (7, 0), (9, 0), (11, 0)]))
            sequences.add(from = (-46, -183), to = (-32, -177), anim = "stonemason_work", frames = 30, next = per_view([(4, 0), (6, 0), (8, 0), (10, 0)]))
            sequences.add(from = (-32, -177), to = (-32, -177), anim = "stonemason_work_2", frames = 30, next = per_view([(6, 0), (8, 0), (10, 0), (12, 0)]))
            sequences.add(from = (-46, -183), to = (-46, -183), anim = "stonemason_work_2", frames = 30, next = per_view([(7, 0), (9, 0), (11, 0), (1, 0)]))
            sequences.add(from = (-32, -177), to = (-46, -183), anim = "stonemason_work_2", frames = 30, next = per_view([(9, 0), (1, 0), (3, 0), (5, 0)]))
            sequences.add(from = (-46, -183), to = (-32, -177), anim = "stonemason_work_2", frames = 30, next = per_view([(8, 0), (10, 0), (0, 0), (2, 0)]))
            sequences.add(from = (-32, -177), to = (-46, -183), anim = "stonemason_walk", frames = 20, next = per_view([(11, 0), (1, 0), (3, 0), (5, 0)]))
            sequences.add(from = (-46, -183), to = (-32, -177), anim = "stonemason_walk", frames = 20, next = per_view([(10, 0), (0, 0), (2, 0), (4, 0)]))
            sequences.add(from = (-32, -177), to = (-32, -177), anim = "stonemason_block", frames = 20, next = per_view([(12, 0), (2, 0), (4, 0), (6, 0)]))
            sequences.add(from = (-46, -183), to = (-46, -183), anim = "stonemason_block", frames = 20, next = per_view([(0, 0), (3, 0), (5, 0), (7, 0)]))
            sequences.add(from = (-32, -177), to = (-67, -34), anim = "stonemason_slide_down", frames = 25)
            sequences.add(from = (-67, -34), to = (-67, -34), anim = "stonemason_slide_down_end", frames = 40)
            sequences.add(from = (-67, -34), to = (-32, -177), anim = "stonemason_climb_up", frames = 40, next = per_view([(0, 0), (2, 0), (4, 0), (6, 0)]))
        }
    }

    function stage_7_carpenter(var p : building_static_params) {
        var script & = unsafe(p.sun_temple().anim_scripts.add("stage_7_carpenter", unmirrored = true, entry = per_view([(18, 0)])))
        script {
            sequences.add(from = (-32, -177), to = (-32, -177), anim = "carpenter_work", frames = 30, next = per_view([(4, 0), (10, 0), (4, 0)]))
            sequences.add(from = (-46, -183), to = (-46, -183), anim = "carpenter_work", frames = 30, next = per_view([(5, 0), (11, 0), (5, 0)]))
            sequences.add(from = (-62, -175), to = (-62, -175), anim = "carpenter_work", frames = 30, next = per_view([(6, 0), (12, 0), (6, 0), (9, 1)]))
            sequences.add(from = (-48, -169), to = (-48, -169), anim = "carpenter_work", frames = 30, next = per_view([(7, 0), (13, 0), (7, 0), (8, 0)]))
            sequences.add(from = (-32, -177), to = (-46, -183), anim = "carpenter_walk", frames = 20, next = per_view([(1, 0), (1, 0), (11, 0), (8, 1)]))
            sequences.add(from = (-46, -183), to = (-62, -175), anim = "carpenter_walk", frames = 20, next = per_view([(2, 0), (2, 0), (12, 0), (15, 0)]))
            sequences.add(from = (-62, -175), to = (-48, -169), anim = "carpenter_walk", frames = 20, next = per_view([(3, 0), (3, 0), (13, 0), (14, 0)]))
            sequences.add(from = (-48, -169), to = (-32, -177), anim = "carpenter_walk", frames = 20, next = per_view([(0, 0), (0, 0), (10, 0), (9, 0)]), back = per_view([(3, 0)]))
            sequences.add(from = (-48, -169), to = (-46, -183), anim = "carpenter_walk", frames = 20, next = per_view([(1, 0)]), back = per_view([(3, 0)]))
            sequences.add(from = (-32, -177), to = (-62, -175), anim = "carpenter_walk", frames = 20, next = per_view([(2, 0)]), back = per_view([(0, 0)]))
            sequences.add(from = (-32, -177), to = (-32, -177), anim = "carpenter_stand", frames = 20, next = per_view([(4, 0), (9, 0), (0, 0)]))
            sequences.add(from = (-46, -183), to = (-46, -183), anim = "carpenter_stand", frames = 20, next = per_view([(5, 0), (8, 1), (1, 0)]))
            sequences.add(from = (-62, -175), to = (-62, -175), anim = "carpenter_stand", frames = 20, next = per_view([(6, 0), (9, 1), (2, 0)]))
            sequences.add(from = (-48, -169), to = (-48, -169), anim = "carpenter_stand", frames = 20, next = per_view([(7, 0), (8, 0), (3, 0)]))
            sequences.add(from = (-48, -169), to = (-67, -34), anim = "carpenter_slide_down", frames = 25, next = per_view([(16, 0)]))
            sequences.add(from = (-46, -183), to = (-88, -44), anim = "carpenter_slide_down", frames = 25, next = per_view([(17, 0)]))
            sequences.add(from = (-88, -44), to = (-88, -44), anim = "carpenter_slide_down_end", frames = 40, next = per_view([(18, 0)]))
            sequences.add(from = (-67, -34), to = (-67, -34), anim = "carpenter_slide_down_end", frames = 40)
            sequences.add(from = (-67, -34), to = (-32, -177), anim = "carpenter_climb_up", frames = 40, next = per_view([(0, 0), (4, 0), (9, 0), (7, 1)]))
        }
    }

    function stage_8_stonemason(var p : building_static_params) {
        var script & = unsafe(p.sun_temple().anim_scripts.add("stage_8_stonemason", unmirrored = true, entry = per_view([(21, 0)])))
        script {
            sequences.add(from = (-41, -113), to = (2, -96), anim = "stonemason_work", frames = 40, next = per_view([(2, 1), (4, 1), (9, 0), (12, 0)]), back = per_view([(7, 0), (10, 0), (13, 0), (1, 0)]))
            sequences.add(from = (-41, -113), to = (-61, -123), anim = "stonemason_work", frames = 40, next = per_view([(3, 1), (5, 1), (11, 0), (14, 0)]), back = per_view([(7, 0), (10, 0), (13, 0), (0, 0)]))
            sequences.add(from = (-41, -113), to = (2, -96), anim = "stonemason_work_2", frames = 40, next = per_view([(4, 1), (0, 1), (6, 0), (15, 0)]), back = per_view([(10, 0), (7, 0), (13, 0), (3, 0)]))
            sequences.add(from = (-41, -113), to = (-61, -123), anim = "stonemason_work_2", frames = 40, next = per_view([(5, 1), (1, 1), (8, 0), (17, 0)]), back = per_view([(10, 0), (7, 0), (13, 0), (2, 0)]))
            sequences.add(from = (-41, -113), to = (2, -96), anim = "stonemason_walk", frames = 30, next = per_view([(0, 1), (2, 1), (6, 0), (9, 0)]), back = per_view([(5, 0), (1, 0), (3, 0), (7, 0)]))
            sequences.add(from = (-41, -113), to = (-61, -123), anim = "stonemason_walk", frames = 30, next = per_view([(1, 1), (3, 1), (8, 0), (11, 0)]), back = per_view([(4, 0), (2, 0), (4, 0), (7, 0)]))
            sequences.add(from = (2, -96), to = (2, -96), anim = "stonemason_work", frames = 30, next = per_view([(2, 1), (4, 1), (9, 0), (12, 0)]))
            sequences.add(from = (-41, -113), to = (-41, -113), anim = "stonemason_work", frames = 30, next = per_view([(2, 0), (3, 0), (10, 0), (13, 0)]))
            sequences.add(from = (-61, -123), to = (-61, -123), anim = "stonemason_work", frames = 30, next = per_view([(3, 1), (5, 1), (11, 0), (14, 0)]))
            sequences.add(from = (2, -96), to = (2, -96), anim = "stonemason_work_2", frames = 30, next = per_view([(4, 1), (0, 1), (6, 0), (12, 0)]))
            sequences.add(from = (-41, -113), to = (-41, -113), anim = "stonemason_work_2", frames = 30, next = per_view([(4, 0), (5, 0), (7, 0), (16, 0)]))
            sequences.add(from = (-61, -123), to = (-61, -123), anim = "stonemason_work_2", frames = 30, next = per_view([(5, 1), (1, 1), (8, 0), (14, 0)]))
            sequences.add(from = (2, -96), to = (2, -96), anim = "stonemason_block", frames = 20, next = per_view([(0, 1), (2, 1), (6, 0), (9, 0)]))
            sequences.add(from = (-41, -113), to = (-41, -113), anim = "stonemason_block", frames = 20, next = per_view([(0, 1), (1, 0), (7, 0), (10, 0)]))
            sequences.add(from = (-61, -123), to = (-61, -123), anim = "stonemason_block", frames = 20, next = per_view([(1, 1), (3, 1), (8, 0), (11, 0)]))
            sequences.add(from = (2, -96), to = (1, 4), anim = "stonemason_slide_down", frames = 25, next = per_view([(18, 0)]))
            sequences.add(from = (-41, -113), to = (-67, -34), anim = "stonemason_slide_down", frames = 25, next = per_view([(19, 1)]))
            sequences.add(from = (-61, -123), to = (-145, -73), anim = "stonemason_slide_down", frames = 25, next = per_view([(20, 0)]))
            sequences.add(from = (1, 4), to = (1, 4), anim = "stonemason_slide_down_end", frames = 40, next = per_view([(21, 0)]))
            sequences.add(from = (-67, -34), to = (-67, -34), anim = "stonemason_slide_down_end", frames = 40, next = per_view([(21, 0)]))
            sequences.add(from = (-145, -73), to = (-145, -73), anim = "stonemason_slide_down_end", frames = 40)
            sequences.add(from = (-67, -34), to = (-41, -113), anim = "stonemason_climb_up", frames = 20, next = per_view([(22, 0)]))
        }
    }

    function stage_9_carpenter(var p : building_static_params) {
        var script & = unsafe(p.sun_temple().anim_scripts.add("stage_9_carpenter", unmirrored = true, entry = per_view([(18, 0)])))
        script {
            sequences.add(from = (46, -115), to = (46, -115), anim = "carpenter_work", frames = 30, next = per_view([(4, 0), (10, 0), (4, 0)]))
            sequences.add(from = (64, -122), to = (64, -122), anim = "carpenter_work", frames = 30, next = per_view([(5, 0), (11, 0), (5, 0)]))
            sequences.add(from = (85, -109), to = (85, -109), anim = "carpenter_work", frames = 30, next = per_view([(6, 0), (12, 0), (6, 0), (9, 1)]))
            sequences.add(from = (66, -101), to = (66, -101), anim = "carpenter_work", frames = 30, next = per_view([(7, 0), (13, 0), (7, 0), (8, 0)]))
            sequences.add(from = (46, -115), to = (64, -122), anim = "carpenter_walk", frames = 20, next = per_view([(1, 0), (1, 0), (11, 0), (8, 1)]))
            sequences.add(from = (64, -122), to = (85, -109), anim = "carpenter_walk", frames = 20, next = per_view([(2, 0), (2, 0), (12, 0), (15, 0)]))
            sequences.add(from = (85, -109), to = (66, -101), anim = "carpenter_walk", frames = 20, next = per_view([(3, 0), (3, 0), (13, 0), (14, 0)]))
            sequences.add(from = (66, -101), to = (46, -115), anim = "carpenter_walk", frames = 20, next = per_view([(0, 0), (0, 0), (10, 0), (9, 0)]), back = per_view([(3, 0)]))
            sequences.add(from = (66, -101), to = (64, -122), anim = "carpenter_walk", frames = 20, next = per_view([(1, 0)]), back = per_view([(3, 0)]))
            sequences.add(from = (46, -115), to = (85, -109), anim = "carpenter_walk", frames = 20, next = per_view([(2, 0)]), back = per_view([(0, 0)]))
            sequences.add(from = (46, -115), to = (46, -115), anim = "carpenter_stand", frames = 20, next = per_view([(4, 0), (9, 0), (0, 0)]))
            sequences.add(from = (64, -122), to = (64, -122), anim = "carpenter_stand", frames = 20, next = per_view([(5, 0), (8, 1), (1, 0)]))
            sequences.add(from = (85, -109), to = (85, -109), anim = "carpenter_stand", frames = 20, next = per_view([(6, 0), (9, 1), (2, 0)]))
            sequences.add(from = (66, -101), to = (66, -101), anim = "carpenter_stand", frames = 20, next = per_view([(7, 0), (8, 0), (3, 0)]))
            sequences.add(from = (66, -101), to = (65, -33), anim = "carpenter_slide_down", frames = 25, next = per_view([(16, 0)]))
            sequences.add(from = (64, -122), to = (87, -44), anim = "carpenter_slide_down", frames = 25, next = per_view([(17, 0)]))
            sequences.add(from = (65, -33), to = (65, -33), anim = "carpenter_slide_down_end", frames = 40, next = per_view([(18, 0)]))
            sequences.add(from = (87, -44), to = (87, -44), anim = "carpenter_slide_down_end", frames = 40)
            sequences.add(from = (65, -33), to = (46, -115), anim = "carpenter_climb_up", frames = 20, next = per_view([(0, 0), (4, 0), (9, 0), (7, 1)]))
        }
    }

    function stage_10_stonemason(var p : building_static_params) {
        var script & = unsafe(p.sun_temple().anim_scripts.add("stage_10_stonemason", unmirrored = true, entry = per_view([(21, 0)])))
        script {
            sequences.add(from = (46, -115), to = (2, -96), anim = "stonemason_work", frames = 40, next = per_view([(2, 1), (4, 1), (9, 0), (12, 0)]), back = per_view([(7, 0), (10, 0), (13, 0), (1, 0)]))
            sequences.add(from = (46, -115), to = (80, -132), anim = "stonemason_work", frames = 40, next = per_view([(3, 1), (5, 1), (11, 0), (14, 0)]), back = per_view([(7, 0), (10, 0), (13, 0), (0, 0)]))
            sequences.add(from = (46, -115), to = (2, -96), anim = "stonemason_work_2", frames = 40, next = per_view([(4, 1), (0, 1), (6, 0), (15, 0)]), back = per_view([(10, 0), (7, 0), (13, 0), (3, 0)]))
            sequences.add(from = (46, -115), to = (80, -132), anim = "stonemason_work_2", frames = 40, next = per_view([(5, 1), (1, 1), (8, 0), (17, 0)]), back = per_view([(10, 0), (7, 0), (13, 0), (2, 0)]))
            sequences.add(from = (46, -115), to = (2, -96), anim = "stonemason_walk", frames = 30, next = per_view([(0, 1), (2, 1), (6, 0), (9, 0)]), back = per_view([(5, 0), (1, 0), (3, 0), (7, 0)]))
            sequences.add(from = (46, -115), to = (80, -132), anim = "stonemason_walk", frames = 30, next = per_view([(1, 1), (3, 1), (8, 0), (11, 0)]), back = per_view([(4, 0), (2, 0), (4, 0), (7, 0)]))
            sequences.add(from = (2, -96), to = (2, -96), anim = "stonemason_work", frames = 30, next = per_view([(2, 1), (4, 1), (9, 0), (12, 0)]))
            sequences.add(from = (46, -115), to = (46, -115), anim = "stonemason_work", frames = 30, next = per_view([(2, 0), (3, 0), (10, 0), (13, 0)]))
            sequences.add(from = (80, -132), to = (80, -132), anim = "stonemason_work", frames = 30, next = per_view([(3, 1), (5, 1), (11, 0), (14, 0)]))
            sequences.add(from = (2, -96), to = (2, -96), anim = "stonemason_work_2", frames = 30, next = per_view([(4, 1), (0, 1), (6, 0), (12, 0)]))
            sequences.add(from = (46, -115), to = (46, -115), anim = "stonemason_work_2", frames = 30, next = per_view([(4, 0), (5, 0), (7, 0), (16, 0)]))
            sequences.add(from = (80, -132), to = (80, -132), anim = "stonemason_work_2", frames = 30, next = per_view([(5, 1), (1, 1), (8, 0), (14, 0)]))
            sequences.add(from = (2, -96), to = (2, -96), anim = "stonemason_block", frames = 20, next = per_view([(0, 1), (2, 1), (6, 0), (9, 0)]))
            sequences.add(from = (46, -115), to = (46, -115), anim = "stonemason_block", frames = 20, next = per_view([(0, 1), (1, 0), (7, 0), (10, 0)]))
            sequences.add(from = (80, -132), to = (80, -132), anim = "stonemason_block", frames = 20, next = per_view([(1, 1), (3, 1), (8, 0), (11, 0)]))
            sequences.add(from = (2, -96), to = (1, 4), anim = "stonemason_slide_down", frames = 25, next = per_view([(18, 0)]))
            sequences.add(from = (46, -115), to = (65, -33), anim = "stonemason_slide_down", frames = 25, next = per_view([(19, 1)]))
            sequences.add(from = (80, -132), to = (146, -73), anim = "stonemason_slide_down", frames = 25, next = per_view([(20, 0)]))
            sequences.add(from = (1, 4), to = (1, 4), anim = "stonemason_slide_down_end", frames = 40, next = per_view([(21, 0)]))
            sequences.add(from = (65, -33), to = (65, -33), anim = "stonemason_slide_down_end", frames = 40, next = per_view([(21, 0)]))
            sequences.add(from = (146, -73), to = (146, -73), anim = "stonemason_slide_down_end", frames = 40)
            sequences.add(from = (-88, -44), to = (-41, -113), anim = "stonemason_climb_up", frames = 20, next = per_view([(0, 0), (1, 0), (2, 0), (3, 0)]))
            sequences.add(from = (-41, -113), to = (2, -96), anim = "stonemason_walk", frames = 30, stop = true)
        }
    }

    function stage_11_carpenter(var p : building_static_params) {
        var script & = unsafe(p.sun_temple().anim_scripts.add("stage_11_carpenter", unmirrored = true, entry = per_view([(18, 0)])))
        script {
            sequences.add(from = (-41, -113), to = (-41, -113), anim = "carpenter_work", frames = 30, next = per_view([(4, 0), (10, 0), (4, 0)]))
            sequences.add(from = (-61, -123), to = (-61, -123), anim = "carpenter_work", frames = 30, next = per_view([(5, 0), (11, 0), (5, 0)]))
            sequences.add(from = (-85, -107), to = (-85, -107), anim = "carpenter_work", frames = 30, next = per_view([(6, 0), (12, 0), (6, 0), (9, 1)]))
            sequences.add(from = (-69, -101), to = (-69, -101), anim = "carpenter_work", frames = 30, next = per_view([(7, 0), (13, 0), (7, 0), (8, 0)]))
            sequences.add(from = (-41, -113), to = (-61, -123), anim = "carpenter_walk", frames = 20, next = per_view([(1, 0), (1, 0), (11, 0), (8, 1)]))
            sequences.add(from = (-61, -123), to = (-85, -107), anim = "carpenter_walk", frames = 20, next = per_view([(2, 0), (2, 0), (12, 0), (15, 0)]))
            sequences.add(from = (-85, -107), to = (-69, -101), anim = "carpenter_walk", frames = 20, next = per_view([(3, 0), (3, 0), (13, 0), (14, 0)]))
            sequences.add(from = (-69, -101), to = (-41, -113), anim = "carpenter_walk", frames = 20, next = per_view([(0, 0), (0, 0), (10, 0), (9, 0)]), back = per_view([(3, 0)]))
            sequences.add(from = (-69, -101), to = (-61, -123), anim = "carpenter_walk", frames = 20, next = per_view([(1, 0)]), back = per_view([(3, 0)]))
            sequences.add(from = (-41, -113), to = (-85, -107), anim = "carpenter_walk", frames = 20, next = per_view([(2, 0)]), back = per_view([(0, 0)]))
            sequences.add(from = (-41, -113), to = (-41, -113), anim = "carpenter_stand", frames = 20, next = per_view([(4, 0), (9, 0), (0, 0)]))
            sequences.add(from = (-61, -123), to = (-61, -123), anim = "carpenter_stand", frames = 20, next = per_view([(5, 0), (8, 1), (1, 0)]))
            sequences.add(from = (-85, -107), to = (-85, -107), anim = "carpenter_stand", frames = 20, next = per_view([(6, 0), (9, 1), (2, 0)]))
            sequences.add(from = (-69, -101), to = (-69, -101), anim = "carpenter_stand", frames = 20, next = per_view([(7, 0), (8, 0), (3, 0)]))
            sequences.add(from = (-69, -101), to = (-67, -34), anim = "carpenter_slide_down", frames = 25, next = per_view([(16, 0)]))
            sequences.add(from = (-61, -123), to = (-88, -44), anim = "carpenter_slide_down", frames = 25, next = per_view([(17, 0)]))
            sequences.add(from = (-88, -44), to = (-88, -44), anim = "carpenter_slide_down_end", frames = 40, next = per_view([(18, 0)]))
            sequences.add(from = (-67, -34), to = (-67, -34), anim = "carpenter_slide_down_end", frames = 40)
            sequences.add(from = (-67, -34), to = (-32, -177), anim = "carpenter_climb_up", frames = 20, next = per_view([(0, 0), (4, 0), (9, 0), (7, 1)]))
        }
    }

    function stage_12_stonemason(var p : building_static_params) {
        var script & = unsafe(p.sun_temple().anim_scripts.add("stage_12_stonemason", unmirrored = true, entry = per_view([(0, 0), (1, 0), (2, 0), (3, 0)])))
        script {
            sequences.add(from = (-67, -34), to = (1, 4), anim = "stonemason_work", frames = 50, next = per_view([(2, 1), (4, 1), (15, 1), (12, 0)]), back = per_view([(1, 0), (3, 0), (5, 0), (7, 0)]))
            sequences.add(from = (-67, -34), to = (-145, -73), anim = "stonemason_work", frames = 50, next = per_view([(3, 1), (5, 1), (8, 0), (14, 0)]), back = per_view([(0, 0), (2, 0), (4, 0), (7, 0)]))
            sequences.add(from = (-67, -34), to = (1, 4), anim = "stonemason_work_2", frames = 50, next = per_view([(4, 1), (6, 1), (17, 1), (6, 0)]), back = per_view([(3, 1), (5, 0), (1, 0), (10, 0)]))
            sequences.add(from = (-67, -34), to = (-145, -73), anim = "stonemason_work_2", frames = 50, next = per_view([(5, 1), (1, 1), (11, 0), (8, 0)]), back = per_view([(2, 1), (4, 0), (0, 0), (10, 0)]))
            sequences.add(from = (-67, -34), to = (1, 4), anim = "stonemason_walk", frames = 40, next = per_view([(6, 0), (2, 1), (19, 1), (9, 0)]), back = per_view([(5, 0), (1, 0), (3, 0), (13, 0)]))
            sequences.add(from = (-67, -34), to = (-145, -73), anim = "stonemason_walk", frames = 40, next = per_view([(1, 1), (3, 1), (14, 0), (11, 0)]), back = per_view([(4, 0), (0, 0), (2, 0), (13, 0)]))
            sequences.add(from = (1, 4), to = (1, 4), anim = "stonemason_work", frames = 30, next = per_view([(15, 1), (0, 1), (19, 0), (12, 0)]))
            sequences.add(from = (-67, -34), to = (-67, -34), anim = "stonemason_work", frames = 30, next = per_view([(2, 0), (3, 0), (4, 0), (5, 0)]))
            sequences.add(from = (-145, -73), to = (-145, -73), anim = "stonemason_work", frames = 30, next = per_view([(1, 1), (3, 1), (5, 1), (14, 0)]))
            sequences.add(from = (1, 4), to = (1, 4), anim = "stonemason_work_2", frames = 30, next = per_view([(17, 1), (2, 1), (12, 0), (6, 1)]))
            sequences.add(from = (-67, -34), to = (-67, -34), anim = "stonemason_work_2", frames = 30, next = per_view([(4, 0), (5, 0), (0, 0), (1, 0)]))
            sequences.add(from = (-145, -73), to = (-145, -73), anim = "stonemason_work_2", frames = 30, next = per_view([(2, 0), (3, 0), (4, 0), (8, 0)]))
            sequences.add(from = (1, 4), to = (1, 4), anim = "stonemason_block", frames = 20, next = per_view([(19, 1), (4, 1), (6, 0), (9, 0)]))
            sequences.add(from = (-67, -34), to = (-67, -34), anim = "stonemason_block", frames = 20, next = per_view([(0, 0), (1, 0), (2, 0), (3, 0)]))
            sequences.add(from = (-145, -73), to = (-145, -73), anim = "stonemason_block", frames = 20, next = per_view([(2, 0), (3, 0), (4, 0), (11, 0)]))
            sequences.add(from = (65, -33), to = (1, 4), anim = "stonemason_work", frames = 50, next = per_view([(17, 1), (19, 1), (0, 1), (12, 0)]), back = per_view([(16, 0), (18, 0), (20, 0), (22, 0)]))
            sequences.add(from = (65, -33), to = (146, -73), anim = "stonemason_work", frames = 50, next = per_view([(18, 1), (20, 1), (22, 0), (26, 0)]), back = per_view([(15, 0), (17, 0), (19, 0), (22, 0)]))
            sequences.add(from = (65, -33), to = (1, 4), anim = "stonemason_work_2", frames = 50, next = per_view([(19, 1), (15, 1), (2, 1), (6, 0)]), back = per_view([(18, 0), (20, 0), (16, 0), (23, 0)]))
            sequences.add(from = (65, -33), to = (146, -73), anim = "stonemason_work_2", frames = 50, next = per_view([(20, 1), (16, 1), (24, 0), (22, 0)]), back = per_view([(17, 0), (19, 0), (15, 0), (23, 0)]))
            sequences.add(from = (65, -33), to = (1, 4), anim = "stonemason_walk", frames = 40, next = per_view([(15, 1), (17, 1), (4, 1), (9, 0)]), back = per_view([(20, 0), (16, 0), (18, 0), (25, 0)]))
            sequences.add(from = (65, -33), to = (146, -73), anim = "stonemason_walk", frames = 40, next = per_view([(16, 1), (18, 1), (26, 0), (24, 0)]), back = per_view([(19, 0), (15, 0), (17, 0), (25, 0)]))
            sequences.add(from = (1, 4), to = (1, 4), anim = "stonemason_work", frames = 30, next = per_view([(17, 0), (18, 0), (19, 0), (20, 0)]))
            sequences.add(from = (65, -33), to = (65, -33), anim = "stonemason_work", frames = 30, next = per_view([(16, 1), (18, 1), (20, 1), (26, 0)]))
            sequences.add(from = (146, -73), to = (146, -73), anim = "stonemason_work", frames = 30, next = per_view([(19, 0), (20, 0), (15, 0), (16, 0)]))
            sequences.add(from = (1, 4), to = (1, 4), anim = "stonemason_work_2", frames = 30, next = per_view([(16, 1), (18, 1), (20, 1), (22, 0)]))
            sequences.add(from = (65, -33), to = (65, -33), anim = "stonemason_work_2", frames = 30, next = per_view([(15, 0), (16, 0), (17, 0), (18, 0)]))
            sequences.add(from = (146, -73), to = (146, -73), anim = "stonemason_work_2", frames = 30, next = per_view([(16, 1), (718, 1), (20, 1), (24, 0)]))
            sequences.add(from = (1, 4), to = (1, 4), anim = "stonemason_block", frames = 20, stop = true)
            sequences.add(from = (65, -33), to = (65, -33), anim = "stonemason_block", frames = 20, stop = true)
            sequences.add(from = (146, -73), to = (146, -73), anim = "stonemason_block", frames = 20, stop = true)
        }
    }
}
