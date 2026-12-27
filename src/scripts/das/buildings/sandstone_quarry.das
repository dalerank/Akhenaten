module sandstone_quarry

require quarry
require building_config

[building(type=sandstone_quarry)]
struct SandstoneQuarry : Quarry {
    function config(var p : building_static_params) {
        self.quarry_config(p)
        p {
            cost = (15, 30, 50, 80, 150)
            damage_risk = 1

            meta { text_id = 162 }
            flags { draw_normal_anim = true }
            output { resource = Resource.sandstone }

            animations {
                Anim preview { pack = Pack.general; id = 197 }
                Anim base { pack = Pack.general; id = 197 }
                Anim work { pos = (54, 15); pack = Pack.spr_ambient; id = 49; max_frames = 16; duration = 2 }
            }
        }
    }
}
