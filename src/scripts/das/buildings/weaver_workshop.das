module weaver_workshop

require workshop
require building_config

[building(type=weaver_workshop)]
struct WeaverWorkshop : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 122)
            animations.base = Anim(pack = Pack.general, id = 122)
            animations.work = Anim(pos = int2(19, -39), pack = Pack.general, id = 122, offset = 1, max_frames = 12, duration = 4)
            overlay_anims.flax = OverlayAnim(pos = int2(45, 3), pack = Pack.general, id = 206, resource = Resource.flax, max_count = 2, default_active = true)
            input.resource = Resource.flax
            output.resource = Resource.linen
            labor_category = LaborCategory.industry_commerce
            meta.text_id = 123
            meta.help_link = "message_building_weaver"
            info_sound = "Wavs/weaver.wav"
            info_advisors.set(int(Advisor.labor))
            city_sound = "weaver_workshop"
            cost.set(16, 30, 50, 100, 150)
            desirability.value.set(-3)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(3)
            laborers.set(12)
            fire_risk.set(4)
            damage_risk.set(3)
        }
    }

    function produce_uptick_per_day() {
        b.base_produce_uptick_per_day()
        b.produce_uptick += self.ptah_complex_bonus()
    }
}
