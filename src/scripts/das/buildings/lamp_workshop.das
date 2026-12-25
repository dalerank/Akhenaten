module lamp_workshop

require workshop
require building_config

[building(type=lamp_workshop)]
struct LampWorkshop : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.expansion, id = 26)
            animations.base = Anim(pack = Pack.expansion, id = 26)
            animations.work = Anim(pos = int2(10, -11), pack = Pack.expansion, id = 26, offset = 1, max_frames = 9, duration = 6, can_reverse = true)
            overlay_anims.pottery = OverlayAnim(pos = int2(50, 20), pack = Pack.expansion, id = 28, resource = Resource.pottery, max_count = 1, default_active = true)
            overlay_anims.oil = OverlayAnim(pos = int2(15, 8), pack = Pack.expansion, id = 29, resource = Resource.oil, max_count = 1, default_active = true)
            input.resource = Resource.oil
            input.resource_second = Resource.pottery
            output.resource = Resource.lamps
            min_houses_coverage = 50
            labor_category = LaborCategory.industry_commerce
            meta.text_id = 314
            meta.help_link = "message_building_lamp_maker"
            info_sound = "Wavs/lampmaker_r.wav"
            info_advisors.set(int(Advisor.labor))
            city_sound = "lamp_workshop"
            cost.set(20, 80, 100, 120, 150)
            desirability.value.set(-4)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(4)
            laborers.set(12)
            fire_risk.set(4, 15, 20, 24, 30)
            damage_risk.set(0)
        }
    }

    function can_work() : bool {
        return b.stored_resource(Resource.oil) > 0 && b.stored_resource(Resource.pottery) > 0
    }
}
