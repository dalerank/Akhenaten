module gemstone_mine

require mine
require building_config

[building(type=gemstone_mine)]
struct GemstoneMine : Mine {
    function config(var p : building_static_params) {
        self.mine_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 188)
            animations.base = Anim(pack = Pack.general, id = 188)
            animations.work = Anim(pos = int2(54, 15), pack = Pack.spr_ambient, id = 48, max_frames = 16, duration = 2, internal_offset = true)
            overlay_anims.gems = OverlayAnim(pos = int2(93, 0), pack = Pack.general, id = 203, resource = Resource.gems, default_active = true)
            output.resource = Resource.gems
            meta.text_id = 163
            meta.help_link = "message_building_gemstone_mine"
            cost.set(50, 75, 100, 150, 300)
            desirability.value.set(-12)
            desirability.step.set(2)
            desirability.step_size.set(2)
            desirability.radius.set(6)
            laborers.set(8)
        }
    }

    function produce_uptick_per_day() {
        self.set_uptick(self.remake_rate(3), self.ptah_complex_bonus())
    }
}
