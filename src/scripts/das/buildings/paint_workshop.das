module paint_workshop

require workshop
require building_config

[building(type=paint_workshop)]
struct PaintWorkshop : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.expansion, id = 27)
            animations.base = Anim(pack = Pack.expansion, id = 27)
            animations.work = Anim(pos = int2(17, -14), pack = Pack.expansion, id = 27, offset = 1, max_frames = 10, duration = 4)
            overlay_anims.henna = OverlayAnim(pos = int2(45, 25), pack = Pack.expansion, id = 30, resource = Resource.henna, max_count = 1, default_active = true)
            input.resource = Resource.henna
            output.resource = Resource.paint
            min_houses_coverage = 50
            labor_category = LaborCategory.industry_commerce
            meta.text_id = 313
            meta.help_link = "message_mission_paint_maker"
            info_sound = "Wavs/paintmaker_r.wav"
            info_advisors.set(int(Advisor.labor))
            city_sound = "paint_workshop"
            cost.set(20, 80, 100, 120, 150)
            desirability.value.set(-4)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(4)
            laborers.set(12)
            fire_risk.set(3)
            damage_risk.set(1)
        }
    }

    function can_work() : bool {
        return b.stored_resource(Resource.henna) > 0
    }
}
