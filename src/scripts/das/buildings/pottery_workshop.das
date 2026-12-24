module pottery_workshop

require workshop
require building_config

[building(type=pottery_workshop)]
struct PotteryWorkshop : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        with (p) {
            animations.preview = Anim(pos = int2(-1, -1), pack = Pack.general, id = 125)
            animations.base = Anim(pos = int2(-1, -1), pack = Pack.general, id = 125)
            animations.work = Anim(pos = int2(36, -4), pack = Pack.general, id = 125, offset = 1, max_frames = 18, duration = 12)
            overlay_anims.clay = OverlayAnim(pos = int2(60, 30), pack = Pack.general, id = 205, offset = 9, resource = Resource.clay, stack = true, step = int2(5, -5), max_count = 8, default_active = true)
            input.resource = Resource.clay
            output.resource = Resource.pottery
            production_rate = 40
            production_rate_dcy.set(100, 80, 70, 60, 50)
            labor_category = LaborCategory.industry_commerce
            meta.text_id = 126
            meta.help_link = "message_potter_history"
            info_sound = "Wavs/pottery.wav"
            info_advisors.set(int(Advisor.labor))
            city_sound = "pottery_workshop"
            cost.set(12, 20, 30, 40, 50)
            desirability.value.set(-4)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(4)
            laborers.set(12)
            fire_risk.set(4)
            damage_risk.set(3)
        }
    }
}
