module bridges

require building_base
require building_config

struct Bridge : BuildingBase {
    function bridge_config(var p : building_static_params) {
        p {
            building_size = 1
            cost = (8, 32, 40, 48, 60)
            fire_proof = true
            damage_proof = true

            flags { is_water_crossing = true; is_infrastructure = true }

            animations {
                Anim preview { pack = Pack.terrain; id = 63 }
                Anim base { pack = Pack.terrain; id = 63 }
            }
        }
    }
}

[building(type=low_bridge)]
struct LowBridge : Bridge {
    function config(var p : building_static_params) {
        self.bridge_config(p)
        p {
            laborers = 0
            fire_risk = 0
            damage_risk = 0

            meta { text_id = 70; help_link = "message_game_concept_water_crossings" }

            low_bridge {
                max_length = 5
                min_length = 2
            }
        }
        let style = p.add_bridge_style(Pack.terrain, 63)
        p.bridge_part(style, BridgePart.ramp_dir_0, 3, int2(0, -30))
        p.bridge_part(style, BridgePart.ramp_dir_2, 0, int2(0, -30))
        p.bridge_part(style, BridgePart.ramp_dir_4, 5, int2(0, -30))
        p.bridge_part(style, BridgePart.ramp_dir_6, 2, int2(0, -30))
        p.bridge_part(style, BridgePart.mid_ne_sw, 4, int2(0, -30))
        p.bridge_part(style, BridgePart.mid_nw_se, 1, int2(0, -30))
    }
}

[building(type=unused_ship_bridge_83)]
struct ShipBridge : Bridge {
    function config(var p : building_static_params) {
        self.bridge_config(p)
        p {
            ship_bridge {
                max_length = 40
                min_length = 5
            }
        }
    }
}
