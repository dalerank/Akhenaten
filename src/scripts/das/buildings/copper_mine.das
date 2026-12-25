module copper_mine

require mine
require building_config

[building(type=copper_mine)]
struct CopperMine : Mine {
    function config(var p : building_static_params) {
        self.mine_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 196)
            animations.base = Anim(pack = Pack.general, id = 196)
            animations.work = Anim(pos = int2(54, 15), pack = Pack.spr_ambient, id = 48, max_frames = 16, duration = 2, internal_offset = true)
            overlay_anims.copper = OverlayAnim(pos = int2(93, 0), pack = Pack.general, id = 203, resource = Resource.copper, default_active = true)
            output.resource = Resource.copper
            meta.text_id = 193
            meta.help_link = "message_building_gold_copper_mine"
            info_sound = "Wavs/gold.wav"
            needs.ore = true
            cost.set(50, 75, 100, 150, 300)
            desirability.value.set(-12)
            desirability.step.set(2)
            desirability.step_size.set(2)
            desirability.radius.set(6)
            laborers.set(10)
        }
    }

    function planner_needs(var needs : building_planner_need_rule) {
        if (game_feature("gameplay_copper_mine_can_build_near_mountains")) {
            needs.ore = false
        }
    }

    function produce_uptick_per_day() {
        self.set_uptick(self.remake_rate(2), self.ptah_complex_bonus())
    }
}
