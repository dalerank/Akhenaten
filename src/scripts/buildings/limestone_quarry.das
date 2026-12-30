module limestone_quarry

require quarry
require building_config

[building(type=limestone_quarry)]
struct LimestoneQuarry : Quarry {
    function config(var p : building_static_params) {
        self.quarry_config(p)
        p {
            cost = (15, 30, 50, 80, 150)
            damage_risk = 2
            nearby_houses_radius = 6

            meta { text_id = 162 }
            flags { draw_normal_anim = true; need_nearby_houses_for_work = true }
            output { resource = Resource.limestone }

            animations {
                Anim preview { pack = Pack.general; id = 170 }
                Anim base { pack = Pack.general; id = 170 }
                Anim work { pos = (54, 15); pack = Pack.spr_ambient; id = 49; max_frames = 16; duration = 2 }
            }
        }
    }
}
