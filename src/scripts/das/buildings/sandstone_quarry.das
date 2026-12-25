module sandstone_quarry

require quarry
require building_config

[building(type=sandstone_quarry)]
struct SandstoneQuarry : Quarry {
    function config(var p : building_static_params) {
        self.quarry_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 197)
            animations.base = Anim(pack = Pack.general, id = 197)
            animations.work = Anim(pos = int2(54, 15), pack = Pack.spr_ambient, id = 49, max_frames = 16, duration = 2)
            output.resource = Resource.sandstone
            meta.text_id = 162
            flags.draw_normal_anim = true
            cost.set(15, 30, 50, 80, 150)
            damage_risk.set(1)
        }
    }
}
