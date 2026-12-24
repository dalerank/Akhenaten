module limestone_quarry

require quarry
require building_config

[building(type=limestone_quarry)]
struct LimestoneQuarry : Quarry {
    function config(var p : building_static_params) {
        self.quarry_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 170)
            animations.base = Anim(pack = Pack.general, id = 170)
            animations.work = Anim(pos = int2(54, 15), pack = Pack.spr_ambient, id = 49, max_frames = 16, duration = 2)
            output.resource = Resource.limestone
            meta.text_id = 162
            nearby_houses_radius = 6
            flags.draw_normal_anim = true
            flags.need_nearby_houses_for_work = true
            cost.set(15, 30, 50, 80, 150)
            damage_risk.set(2)
        }
    }
}
