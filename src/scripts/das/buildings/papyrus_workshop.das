module papyrus_workshop

require workshop
require building_config

[building(type=papyrus_workshop)]
struct PapyrusWorkshop : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 44)
            animations.base = Anim(pack = Pack.general, id = 44)
            animations.work = Anim(pos = int2(7, -10), pack = Pack.general, id = 44, offset = 1, max_frames = 10, duration = 4)
            overlay_anims.reeds = OverlayAnim(pos = int2(35, 4), pack = Pack.general, id = 206, resource = Resource.reeds, max_count = 2, default_active = true)
            input.resource = Resource.reeds
            output.resource = Resource.papyrus
            progress_max = 400
            production_rate = 50
            production_rate_dcy.set(100, 80, 70, 60, 50)
            labor_category = LaborCategory.industry_commerce
            meta.text_id = 190
            meta.help_link = "message_building_papyrus_maker"
            info_sound = "Wavs/paper.wav"
            info_advisors.set(int(Advisor.labor))
            cost.set(20, 30, 50, 100, 200)
            desirability.value.set(-4)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(4)
            laborers.set(12)
            fire_risk.set(4)
            damage_risk.set(2)
        }
    }
}
