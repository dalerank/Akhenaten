module granite_quarry

require quarry
require building_config

[building(type=granite_quarry)]
struct GraniteQuarry : Quarry {
    function config(var p : building_static_params) {
        self.quarry_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 38)
            animations.base = Anim(pack = Pack.general, id = 38)
            animations.work = Anim(pos = int2(54, 15), pack = Pack.spr_ambient, id = 49, max_frames = 16, duration = 2)
            output.resource = Resource.granite
            meta.text_id = 162
            info_sound = "Wavs/marble.wav"
            flags.draw_normal_anim = true
            cost.set(20, 40, 80, 150, 200)
            damage_risk.set(1)
        }
    }
}
