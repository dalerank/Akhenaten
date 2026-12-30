module stone_quarry

require quarry
require building_config

[building(type=stone_quarry)]
struct StoneQuarry : Quarry {
    function config(var p : building_static_params) {
        self.quarry_config(p)
        p {
            cost = (15, 30, 50, 80, 150)
            damage_risk = 2

            meta { text_id = 118 }
            output { resource = Resource.stone }

            animations {
                Anim preview { pack = Pack.general; id = 187 }
                Anim base { pack = Pack.general; id = 187 }
                Anim work {
                    pos = (84, 15)
                    pack = Pack.spr_ambient
                    id = 49
                    max_frames = 6
                    duration = 3
                    internal_offset = true
                }
                Anim work_2 {
                    pos = (44, 20)
                    pack = Pack.spr_ambient
                    id = 49
                    offset = 7
                    max_frames = 6
                    duration = 3
                    internal_offset = true
                }
            }
        }
    }

    function update_day() {
        b.base_update_day()
        b.set_slot_animation(0, b.worker_percentage > 50 ? "work_2" : "none")
    }
}
