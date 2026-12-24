module gold_mine

require mine
require building_config

[building(type=gold_mine)]
struct GoldMine : Mine {
    function config(var p : building_static_params) {
        self.mine_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 185)
            animations.base = Anim(pack = Pack.general, id = 185)
            animations.work = Anim(pos = int2(54, 15), pack = Pack.spr_ambient, id = 48, max_frames = 16, duration = 2, internal_offset = true)
            output.resource = Resource.gold
            meta.text_id = 162
            meta.help_link = "message_building_gold_copper_mine"
            info_sound = "Wavs/gold.wav"
            needs.ore = true
            flags.draw_normal_anim = true
            cost.set(50, 100, 150, 250, 400)
            desirability.value.set(-16)
            desirability.step.set(2)
            desirability.step_size.set(3)
            desirability.radius.set(6)
            laborers.set(12)
        }
    }

    function produce_uptick_per_day() {
        let reduced = game_feature("gameplay_change_goldmine_reduced_production")
        self.set_uptick(reduced ? max(b.num_workers / 10, 1) : b.num_workers, self.ptah_complex_bonus())
    }
}
