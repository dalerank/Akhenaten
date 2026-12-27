module abu_simbel

require monument

struct ViewArt {
    image : string
    offset : int
    two_per_art_stage : bool
}

[building(type=abu_simbel)]
struct AbuSimbel : Monument {
    function config(var p : building_static_params) {
        self.monument_config(p, "message_building_abu_simbel")
        self.add_art(p)
        p {
            building_size = 3
            info_title_id = "#building_abu_simbel"

            flags { no_map_edge_margin = true }

            abu_simbel {
                work_tile = (6, -8)

                parts.add(id = "main", dx = 1, dy = 7, kind = "cliff_north_end")
                parts.add(id = "south_end", dx = 1, dy = -11, kind = "cliff_south_end")
                parts.add(id = "back_1", dx = -5, dy = 4, kind = "cliff_back")
                parts.add(id = "back_2", dx = -5, dy = 1, kind = "cliff_back")
                parts.add(id = "back_3", dx = -5, dy = -2, kind = "cliff_back")
                parts.add(id = "back_4", dx = -5, dy = -5, kind = "cliff_back")
                parts.add(id = "back_5", dx = -5, dy = -8, kind = "cliff_back")
                parts.add(id = "north_side", dx = -2, dy = 7, kind = "cliff_north")
                parts.add(id = "south_side", dx = -2, dy = -11, kind = "cliff_south")
                parts.add(id = "north_corner", dx = -5, dy = 7, kind = "cliff_north_corner")
                parts.add(id = "south_corner", dx = -5, dy = -11, kind = "cliff_south_corner")
                parts.add(id = "inner_facade", dx = -2, dy = -2, kind = "facade_inner")
                parts.add(id = "door_facade", dx = 1, dy = -2, kind = "facade_door")
                parts.add(id = "entrance", dx = 4, dy = -2, kind = "entrance")
                parts.add(id = "north_statue", dx = -2, dy = 1, kind = "statue_north")
                parts.add(id = "south_statue", dx = -2, dy = -8, kind = "statue_south")

                scaffolds.add(scaffold = 1, name = "tier1_left", image = "scaffold_a", view0 = (243, -99), view3 = (-411, -247))
                scaffolds.add(scaffold = 2, name = "tier1_middle", image = "scaffold_a", view0 = (401, -178), view3 = (-253, -171))
                scaffolds.add(scaffold = 3, name = "tier1_right", image = "scaffold_a", view0 = (540, -244), view3 = (-114, -101))
                scaffolds.add(scaffold = 4, name = "tier2_left", image = "scaffold_a", view0 = (243, -159), view3 = (-411, -307))
                scaffolds.add(scaffold = 5, name = "tier2_middle", image = "scaffold_a", view0 = (401, -238), view3 = (-253, -231))
                scaffolds.add(scaffold = 6, name = "tier2_right", image = "scaffold_a", view0 = (540, -304), view3 = (-114, -161))
                scaffolds.add(scaffold = 7, name = "tier3_left", image = "scaffold_b", view0 = (228, -269), view3 = (-396, -417))
                scaffolds.add(scaffold = 8, name = "tier3_middle", image = "scaffold_b", view0 = (386, -348), view3 = (-238, -341))
                scaffolds.add(scaffold = 9, name = "tier3_right", image = "scaffold_b", view0 = (525, -414), view3 = (-99, -271))
                scaffolds.add(scaffold = 10, name = "tier4_left", image = "scaffold_b", view0 = (208, -384), view3 = (-376, -532))
                scaffolds.add(scaffold = 11, name = "tier4_middle", image = "scaffold_b", view0 = (366, -463), view3 = (-218, -456))
                scaffolds.add(scaffold = 12, name = "tier4_right", image = "scaffold_b", view0 = (505, -529), view3 = (-79, -386))

                stages.add(stage = 0, hint = "raise the tier 1 left scaffold", scaffold = "tier1_left", work = 200)
                stages.add(stage = 1, hint = "raise the tier 2 left scaffold", scaffold = "tier2_left", work = 200)
                stages.add(stage = 2, hint = "raise the tier 3 left scaffold", scaffold = "tier3_left", work = 250)
                stages.add(stage = 3, hint = "raise the tier 4 left scaffold", scaffold = "tier4_left", work = 300)
                stages.add(stage = 4, hint = "raise the tier 1 middle scaffold", scaffold = "tier1_middle", work = 170)
                stages.add(stage = 5, hint = "raise the tier 2 middle scaffold", scaffold = "tier2_middle", work = 200)
                stages.add(stage = 6, hint = "raise the tier 3 middle scaffold", scaffold = "tier3_middle", work = 250)
                stages.add(stage = 7, hint = "raise the tier 4 middle scaffold", scaffold = "tier4_middle", work = 300)
                stages.add(stage = 8, hint = "raise the tier 1 right scaffold", scaffold = "tier1_right", work = 300)
                stages.add(stage = 9, hint = "raise the tier 2 right scaffold", scaffold = "tier2_right", work = 300)
                stages.add(stage = 10, hint = "raise the tier 3 right scaffold", scaffold = "tier3_right", work = 350)
                stages.add(stage = 11, hint = "raise the tier 4 right scaffold", scaffold = "tier4_right", work = 400)
                stages.add(stage = 12, hint = "north statue, carving 1", art = "north_statue", work = 1550)
                stages.add(stage = 13, hint = "door facade, carving 1", art = "door_facade", work = 1000)
                stages.add(stage = 14, hint = "inner facade, carving 1", art = "inner_facade", work = 950)
                stages.add(stage = 15, hint = "south statue, carving 1", art = "south_statue", work = 1050)
                stages.add(stage = 16, hint = "lower the tier 4 left scaffold", scaffold = "tier4_left", work = 500)
                stages.add(stage = 17, hint = "north statue, carving 2", art = "north_statue", work = 1050)
                stages.add(stage = 18, hint = "lower the tier 4 middle scaffold", scaffold = "tier4_middle", work = 500)
                stages.add(stage = 19, hint = "door facade, carving 2", art = "door_facade", work = 1200)
                stages.add(stage = 20, hint = "lower the tier 3 middle scaffold", scaffold = "tier3_middle", work = 400)
                stages.add(stage = 21, hint = "inner facade, carving 2", art = "inner_facade", work = 1100)
                stages.add(stage = 22, hint = "lower the tier 4 right scaffold", scaffold = "tier4_right", work = 500)
                stages.add(stage = 23, hint = "south statue, carving 2", art = "south_statue", work = 1000)
                stages.add(stage = 24, hint = "lower the tier 3 left scaffold", scaffold = "tier3_left", work = 400)
                stages.add(stage = 25, hint = "north statue, carving 3", art = "north_statue", work = 1000)
                stages.add(stage = 26, hint = "door facade, carving 3", art = "door_facade", work = 900)
                stages.add(stage = 27, hint = "lower the tier 3 right scaffold", scaffold = "tier3_right", work = 300)
                stages.add(stage = 28, hint = "south statue, carving 3", art = "south_statue", work = 1000)
                stages.add(stage = 29, hint = "north statue, carving 4", art = "north_statue", work = 1200)
                stages.add(stage = 30, hint = "inner facade, carving 3", art = "inner_facade", work = 900)
                stages.add(stage = 31, hint = "south statue, carving 4", art = "south_statue", work = 400)
                stages.add(stage = 32, hint = "lower the tier 2 left scaffold", scaffold = "tier2_left", work = 300)
                stages.add(stage = 33, hint = "north statue, carving 5", art = "north_statue", work = 500)
                stages.add(stage = 34, hint = "lower the tier 2 middle scaffold", scaffold = "tier2_middle", work = 300)
                stages.add(stage = 35, hint = "door facade, carving 4", art = "door_facade", work = 800)
                stages.add(stage = 36, hint = "lower the tier 2 right scaffold", scaffold = "tier2_right", work = 300)
                stages.add(stage = 37, hint = "south statue, carving 5", art = "south_statue", work = 900)
                stages.add(stage = 38, hint = "lower the tier 1 left scaffold", scaffold = "tier1_left", work = 300)
                stages.add(stage = 39, hint = "north statue, carving 6", art = "north_statue", work = 900)
                stages.add(stage = 40, hint = "lower the tier 1 middle scaffold", scaffold = "tier1_middle", work = 200)
                stages.add(stage = 41, hint = "inner facade, carving 4", art = "inner_facade", work = 500)
                stages.add(stage = 42, hint = "door facade, carving 5", art = "door_facade", work = 500)
                stages.add(stage = 43, hint = "entrance, carving 1", art = "entrance", work = 400)
                stages.add(stage = 44, hint = "inner facade, carving 5", art = "inner_facade", work = 350)
                stages.add(stage = 45, hint = "lower the tier 1 right scaffold", scaffold = "tier1_right", work = 200)
                stages.add(stage = 46, hint = "south statue, carving 6", art = "south_statue", work = 700)
                stages.add(stage = 47, hint = "north statue, carving 7", art = "north_statue", work = 300)
                stages.add(stage = 48, hint = "door facade, carving 6", art = "door_facade", work = 400)
                stages.add(stage = 49, hint = "inner facade, carving 6", art = "inner_facade", work = 300)
                stages.add(stage = 50, hint = "south statue, carving 7", art = "south_statue", work = 500)
                stages.add(stage = 51, hint = "north statue, carving 8", art = "north_statue", work = 400)
                stages.add(stage = 52, hint = "south statue, carving 8", art = "south_statue", work = 300)
                stages.add(stage = 53, hint = "north statue, carving 9", art = "north_statue", work = 300)
                stages.add(stage = 54, hint = "south statue, carving 9", art = "south_statue", work = 600)
                stages.add(stage = 55, hint = "entrance, carving 2", art = "entrance", work = 400)
            }
        }
        self.add_part_kinds(p)
    }

    function add_art(var p : building_static_params) {
        p {
            animations {
                Anim part10_side { pack = Pack.abusimbel; id = 1 }
                Anim part10_front { pack = Pack.abusimbel; id = 2 }
                Anim part7_side { pack = Pack.abusimbel; id = 3 }
                Anim part7_front { pack = Pack.abusimbel; id = 4 }
                Anim part8 { pack = Pack.abusimbel; id = 5 }
                Anim part9 { pack = Pack.abusimbel; id = 6 }
                Anim statue_view_1 { pack = Pack.abusimbel; id = 7 }
                Anim statue_view_0 { pack = Pack.abusimbel; id = 8 }
                Anim statue_view_3 { pack = Pack.abusimbel; id = 9 }
                Anim statue_view_2 { pack = Pack.abusimbel; id = 10 }
                Anim facade_view_0 { pack = Pack.abusimbel; id = 11 }
                Anim facade_view_3 { pack = Pack.abusimbel; id = 12 }
                Anim facade_view_1 { pack = Pack.abusimbel; id = 13 }
                Anim facade_view_2 { pack = Pack.abusimbel; id = 14 }
                Anim scaffold_a { pack = Pack.abusimbel; id = 15 }
                Anim scaffold_b { pack = Pack.abusimbel; id = 16 }
                Anim preview { pack = Pack.abusimbel; id = 2 }
            }
        }
    }

    function add_part_kinds(var p : building_static_params) {
        p {
            abu_simbel {
                part_kinds.add(kind = 0, name = "cliff_back", hint = "cliff behind the facade", size = 3, on_rock = true, family = "facade_view", rotate = 0)
                part_kinds.add(kind = 1, name = "cliff_north", hint = "north cliff side", size = 3, on_rock = true, family = "facade_view", rotate = 1)
                part_kinds.add(kind = 2, name = "cliff_south", hint = "south cliff side", size = 3, on_rock = true, family = "facade_view", rotate = 3)
                part_kinds.add(kind = 3, name = "cliff_north_corner", hint = "north back corner", size = 3, on_rock = true, family = "statue_view", rotate = 0)
                part_kinds.add(kind = 4, name = "cliff_south_corner", hint = "south back corner", size = 3, on_rock = true, family = "statue_view", rotate = 3)
                part_kinds.add(kind = 5, name = "cliff_north_end", hint = "north front end", size = 3, on_rock = true, family = "statue_view", rotate = 1)
                part_kinds.add(kind = 6, name = "cliff_south_end", hint = "south front end", size = 3, on_rock = true, family = "statue_view", rotate = 2)
            }
        }
        self.add_viewed_kind(p, 7, "facade_inner", "facade between the statues", 3, true, [
            ViewArt(image = "part7_front", two_per_art_stage = true),
            ViewArt(image = "part7_side"),
            ViewArt(image = "part7_side", offset = 1),
            ViewArt(image = "part7_front", offset = 1, two_per_art_stage = true)
        ])
        self.add_viewed_kind(p, 8, "facade_door", "facade with the door", 3, true, [
            ViewArt(image = "part8", two_per_art_stage = true),
            ViewArt(image = "part8", offset = 15),
            ViewArt(image = "part8", offset = 14),
            ViewArt(image = "part8", offset = 1, two_per_art_stage = true)
        ])
        self.add_viewed_kind(p, 9, "entrance", "entrance on open ground", 3, false, [
            ViewArt(image = "part9", two_per_art_stage = true),
            ViewArt(image = "part9", offset = 1, two_per_art_stage = true),
            ViewArt(image = "part9", two_per_art_stage = true),
            ViewArt(image = "part9", offset = 1, two_per_art_stage = true)
        ])
        self.add_viewed_kind(p, 10, "statue_north", "north statue block", 6, true, [
            ViewArt(image = "part10_front", two_per_art_stage = true),
            ViewArt(image = "part10_side"),
            ViewArt(image = "part10_side", offset = 1),
            ViewArt(image = "part10_front", offset = 1, two_per_art_stage = true)
        ])
        self.add_viewed_kind(p, 11, "statue_south", "south statue block", 6, true, [
            ViewArt(image = "part10_front", two_per_art_stage = true),
            ViewArt(image = "part10_side"),
            ViewArt(image = "part10_side", offset = 1),
            ViewArt(image = "part10_front", offset = 1, two_per_art_stage = true)
        ])
    }

    function add_viewed_kind(var p : building_static_params; kind : int; name, hint : string; size : int; on_rock : bool; views : array<ViewArt>) {
        var row & = unsafe(p.abu_simbel().part_kinds.add(kind = kind, name = name, hint = hint, size = size, on_rock = on_rock))
        for (view in views) {
            row.views.add(image = view.image, offset = view.offset, two_per_art_stage = view.two_per_art_stage)
        }
    }
}
