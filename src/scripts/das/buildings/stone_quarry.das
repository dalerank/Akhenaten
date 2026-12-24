module stone_quarry

require quarry
require building_config

[building(type=stone_quarry)]
struct StoneQuarry : Quarry {
    function config(var p : building_static_params) {
        self.quarry_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 187)
            animations.base = Anim(pack = Pack.general, id = 187)
            animations.work = Anim(pos = int2(84, 15), pack = Pack.spr_ambient, id = 49, max_frames = 6, duration = 3, internal_offset = true)
            animations.work_2 = Anim(pos = int2(44, 20), pack = Pack.spr_ambient, id = 49, offset = 7, max_frames = 6, duration = 3, internal_offset = true)
            output.resource = Resource.stone
            meta.text_id = 118
            cost.set(15, 30, 50, 80, 150)
            damage_risk.set(2)
        }
    }

    function update_day() {
        b.base_update_day()
        b.set_slot_animation(0, b.worker_percentage > 50 ? "work_2" : "none")
    }
}
