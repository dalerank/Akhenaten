module bridges

require building_base
require building_config

struct Bridge : BuildingBase {
    function bridge_config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.terrain, id = 63)
            animations.base = Anim(pack = Pack.terrain, id = 63)
            building_size = 1
            fire_proof = true
            damage_proof = true
            cost.set(8, 32, 40, 48, 60)
            flags.is_water_crossing = true
            flags.is_infrastructure = true
        }
    }
}

[building(type=low_bridge)]
struct LowBridge : Bridge {
    function config(var p : building_static_params) {
        self.bridge_config(p)
        with (p) {
            meta.text_id = 70
            meta.help_link = "message_game_concept_water_crossings"
            laborers.set(0)
            fire_risk.set(0)
            damage_risk.set(0)
        }
        with (p.low_bridge()) {
            max_length = uint8(5)
            min_length = uint8(2)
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
        with (p.ship_bridge()) {
            max_length = uint8(40)
            min_length = uint8(5)
        }
    }
}
