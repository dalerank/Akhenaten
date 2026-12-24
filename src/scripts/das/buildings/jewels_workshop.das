module jewels_workshop

require workshop
require building_config

[building(type=jewels_workshop)]
struct JewelsWorkshop : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 119)
            animations.base = Anim(pack = Pack.general, id = 119)
            animations.work = Anim(pos = int2(7, -10), pack = Pack.general, id = 119, offset = 1, max_frames = 9)
            overlay_anims.gems = OverlayAnim(pos = int2(65, 3), pack = Pack.general, id = 200, resource = Resource.gems, max_count = 2, default_active = true)
            input.resource = Resource.gems
            output.resource = Resource.luxury_goods
            meta.text_id = 125
            meta.help_link = "message_building_jeweler_and_luxury_goods"
            info_sound = "Wavs/jewelry.wav"
            info_advisors.set(int(Advisor.labor))
            city_sound = "jewels_workshop"
            labor_category = LaborCategory.industry_commerce
            cost.set(18, 30, 50, 100, 200)
            desirability.value.set(-2)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(2)
            laborers.set(12)
            fire_risk.set(4)
            damage_risk.set(0)
        }
        with (p.jewels_workshop()) {
            material_reduction_per_nearby_workshop = 5
        }
    }

    function produce_uptick_per_day() {
        b.base_produce_uptick_per_day()
        b.produce_uptick += self.ptah_complex_bonus()
    }

    function can_work() : bool {
        return true
    }
}
