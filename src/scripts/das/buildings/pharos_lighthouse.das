module pharos_lighthouse

require monument

[building(type=pharos_lighthouse)]
struct PharosLighthouse : Monument {
    function config(var p : building_static_params) {
        self.monument_config(p, "message_building_pharos_lighthouse")
        self.stage_art(p, Pack.lthouse_1, 10)
        p {
            building_size = 6
            cost = (0, 0, 0, 0, 0)
            info_title_id = "#building_pharos_lighthouse"
            guild_worker_terrain = TerrainUsage.any

            flags { no_map_edge_margin = true }

            pharos_lighthouse {
                stages.add(stage = 0, hint = "laying the foundation", stonemason = 400, text = 133)
                stages.add(stage = 1, hint = "foundation and parquet floor", stonemason = 400, text = 134)
                stages.add(stage = 2, hint = "first tier", stonemason = 410, carpenter = 300, text = 135)
                stages.add(stage = 3, hint = "first tier", stonemason = 600, carpenter = 350, text = 135)
                stages.add(stage = 4, hint = "second octagonal tier", stonemason = 355, carpenter = 600, text = 136)
                stages.add(stage = 5, hint = "cupola", stonemason = 500, carpenter = 500, text = 137)
                stages.add(stage = 6, hint = "cupola", stonemason = 500, carpenter = 500, text = 137)
                stages.add(stage = 7, hint = "removing the scaffolding", stonemason = 500, carpenter = 500, text = 138)
                stages.add(stage = 8, hint = "last scaffolding, finishing", stonemason = 400, text = 139)
            }
        }
    }
}
