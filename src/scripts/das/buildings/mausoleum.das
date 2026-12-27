module mausoleum

require monument

struct Config {
    looks : int = 3
    art_stages : int = 3
    art_parts : string[4] = fixed_array("a", "b", "c", "d")
    ground_images : int = 16
}

let settings = Config()

[building(type=mausoleum)]
struct Mausoleum : Monument {
    function config(var p : building_static_params) {
        self.monument_config(p, "message_building_mausoleum")
        self.add_art(p)
        p {
            building_size = 22
            cost = (3500, 4500, 6000, 8500, 12000)
            info_title_id = "#building_mausoleum"
            guild_worker_terrain = TerrainUsage.any

            mausoleum {
                leveled = "leveled"
                unbuilt = "walkway"

                placement_resources.add(resource = Resource.sandstone, count = 240)

                fence_tokens.add(token = ".", kind = 4)
                fence_tokens.add(token = "W", kind = 4, walkway = true)
                fence_tokens.add(token = "5", kind = 5)
                fence_tokens.add(token = "6", kind = 6)
                fence_tokens.add(token = "7", kind = 7)
                fence_tokens.add(token = "w", kind = 7, walkway = true)
                fence_tokens.add(token = "8", kind = 8)
                fence_tokens.add(token = "9", kind = 9)
                fence_tokens.add(token = "a", kind = 10, pair_dy = 1)
                fence_tokens.add(token = "A", kind = 11)
                fence_tokens.add(token = "b", kind = 12, pair_dy = 1)
                fence_tokens.add(token = "B", kind = 13)

                blocks.add(hint = "#0 sandstone block 0", offset = (2, 2), size = 4, kind = 0)
                blocks.add(hint = "#1 sandstone block 1", offset = (6, 2), size = 4, kind = 1)
                blocks.add(hint = "#2 sandstone block 2", offset = (10, 2), size = 4, kind = 2)
                blocks.add(hint = "#3 sandstone block 3", offset = (14, 2), size = 4, kind = 3)

                fence_map = [
                    "W . 8 8 5 5 8 8 5 5 8 8 5 5 8 8 5 5 6 7 6 w",
                    ". . . . 5 5 . . 5 5 . . 5 5 . . 5 5 . a a a",
                    ". . # # # # # # # # # # # # # # # # . A A A",
                    ". . # # # # # # # # # # # # # # # # 5 5 5 5",
                    ". . # # # # # # # # # # # # # # # # 5 5 5 5",
                    ". . # # # # # # # # # # # # # # # # . b b b",
                    ". . . . 5 5 . . 5 5 . . 5 5 . . 5 5 . B B B",
                    "W . 9 9 5 5 9 9 5 5 9 9 5 5 9 9 5 5 6 7 6 w"
                ]

                fence_links.add(offset = (2, 1), block_index = 0, pair = 0)
                fence_links.add(offset = (2, 6), block_index = 0, pair = 2)
                fence_links.add(offset = (6, 1), block_index = 1, pair = 0)
                fence_links.add(offset = (6, 6), block_index = 1, pair = 2)
                fence_links.add(offset = (10, 1), block_index = 2, pair = 0)
                fence_links.add(offset = (10, 6), block_index = 2, pair = 2)
                fence_links.add(offset = (14, 1), block_index = 3, pair = 0)
                fence_links.add(offset = (14, 6), block_index = 3, pair = 2)
                fence_links.add(offset = (5, 1), block_index = 0, pair = 1)
                fence_links.add(offset = (5, 6), block_index = 0, pair = 3)
                fence_links.add(offset = (9, 1), block_index = 1, pair = 1)
                fence_links.add(offset = (9, 6), block_index = 1, pair = 3)
                fence_links.add(offset = (13, 1), block_index = 2, pair = 1)
                fence_links.add(offset = (13, 6), block_index = 2, pair = 3)
                fence_links.add(offset = (17, 1), block_index = 3, pair = 1)
                fence_links.add(offset = (17, 6), block_index = 3, pair = 3)
            }
        }
    }

    function add_art(var p : building_static_params) {
        p {
            animations {
                for (look in range(settings.looks)) {
                    for (stage in range(settings.art_stages)) {
                        for (name, part in settings.art_parts, count()) {
                            let order = (look * settings.art_stages + stage) * length(settings.art_parts) + part
                            let pack = self.pack_after(Pack.maus0_1a, order)
                            for (view in range(2)) {
                                Anim "m{look}_{stage + 1}{name}{view + 1}" { pack = pack; id = 1; offset = view }
                            }
                        }
                    }
                }
                for (image in range(settings.ground_images)) {
                    Anim "g{image}" { pack = Pack.lib_mausoleum_0; id = 1; offset = image }
                }
                Anim preview { pack = Pack.maus0_3a; id = 1 }
                Anim walkway { pack = Pack.pyramid; id = 8 }
                Anim walkway_alex { pack = Pack.lib_maus_carryover; id = 5 }
                Anim leveled { pack = Pack.terrain; id = 10 }
            }
        }
    }

    function setup_building_variant(var p : PlannerPreview) {
        p.custom_variant = 0
    }

    function next_building_variant(var p : PlannerPreview) {
        p.custom_variant = p.current_variant < 0 ? 0 : (p.current_variant + 1) % settings.looks
    }

    function update_building_variant(var p : PlannerPreview) {
        p.building_variant = max(p.custom_variant, 0) % settings.looks
    }
}
