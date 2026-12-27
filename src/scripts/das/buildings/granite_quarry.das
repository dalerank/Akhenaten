module granite_quarry

require quarry
require building_config

[building(type=granite_quarry)]
struct GraniteQuarry : Quarry {
    function config(var p : building_static_params) {
        self.quarry_config(p)
        p {
            cost = (20, 40, 80, 150, 200)
            damage_risk = 1
            info_sound = "Wavs/marble.wav"

            meta { text_id = 162 }
            flags { draw_normal_anim = true }
            output { resource = Resource.granite }

            animations {
                Anim preview { pack = Pack.general; id = 38 }
                Anim base { pack = Pack.general; id = 38 }
                Anim work { pos = (54, 15); pack = Pack.spr_ambient; id = 49; max_frames = 16; duration = 2 }
            }
        }
    }
}
