module royal_tombs

require monument

struct RoyalTomb : Monument {
    function tomb_config(var p : building_static_params) {
        self.monument_config(p, "message_building_royal_burial_tomb")
        p {
            building_size = 1
            cost = (0, 0, 0, 0, 0)
            guild_worker_terrain = TerrainUsage.any

            flags { no_map_edge_margin = true }
        }
    }
}

[building(type=small_royal_tomb)]
struct SmallRoyalTomb : RoyalTomb {
    function config(var p : building_static_params) {
        self.tomb_config(p)
        p {
            info_title_id = "#building_small_royal_tomb"

            animations {
                Anim preview { pack = Pack.tomb_thutmos_final; id = 11; offset = 12 }
            }

            small_royal_tomb { art_pack = Pack.tomb_thutmos }
        }
    }
}

[building(type=medium_royal_tomb)]
struct MediumRoyalTomb : RoyalTomb {
    function config(var p : building_static_params) {
        self.tomb_config(p)
        p {
            info_title_id = "#building_medium_royal_tomb"

            animations {
                Anim preview { pack = Pack.tomb_tutankhamun_final; id = 11; offset = 12 }
            }

            medium_royal_tomb { art_pack = Pack.tomb_tutankhamun }
        }
    }
}

[building(type=large_royal_tomb)]
struct LargeRoyalTomb : RoyalTomb {
    function config(var p : building_static_params) {
        self.tomb_config(p)
        p {
            info_title_id = "#building_large_royal_tomb"

            animations {
                Anim preview { pack = Pack.tomb_seti_final; id = 21; offset = 12 }
            }

            large_royal_tomb { art_pack = Pack.tomb_seti }
        }
    }
}

[building(type=grand_royal_tomb)]
struct GrandRoyalTomb : RoyalTomb {
    function config(var p : building_static_params) {
        self.tomb_config(p)
        p {
            info_title_id = "#building_grand_royal_tomb"

            animations {
                Anim preview { pack = Pack.tomb_ramses_final; id = 25; offset = 12 }
            }

            grand_royal_tomb { art_pack = Pack.tomb_ramses }
        }
    }
}
