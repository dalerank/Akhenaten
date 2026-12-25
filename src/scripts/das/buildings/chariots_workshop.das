module chariots_workshop

require workshop
require building_config

[building(type=chariots_workshop)]
struct ChariotsWorkshop : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 120)
            animations.base = Anim(pack = Pack.general, id = 120)
            animations.work = Anim(pos = int2(81, -31), pack = Pack.general, id = 120, offset = 1, max_frames = 11, duration = 5)
            overlay_anims.timber = OverlayAnim(pos = int2(166, -23), pack = Pack.general, id = 202, resource = Resource.timber, max_count = 4, default_active = true)
            overlay_anims.weapons = OverlayAnim(pos = int2(136, -8), pack = Pack.general, id = 201, resource = Resource.weapons, max_count = 4, default_active = true)
            input.resource = Resource.timber
            input.resource_second = Resource.weapons
            output.resource = Resource.chariots
            production_rate = 20
            production_rate_dcy.set(100, 80, 70, 60, 50)
            labor_category = LaborCategory.military
            meta.text_id = 185
            meta.help_link = "message_building_weapongsmith_and_chariot_maker"
            info_sound = "Wavs/chariot.wav"
            info_advisors.set(int(Advisor.military), int(Advisor.trade))
            city_sound = "chariots_workshop"
            building_size = 4
            cost.set(50, 200, 250, 300, 375)
            desirability.value.set(-6)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(6)
            laborers.set(30)
            fire_risk.set(4, 15, 20, 24, 30)
            damage_risk.set(0)
        }
    }

    function update_animation() {
        b.base_update_animation()
        let needs_weapons = game_feature("gameplay_chariots_workshop_needs_weapons")
        b.second_input = needs_weapons ? b.params().input.resource_second : Resource.none
        if (b.play_animation && !self.can_work()) {
            b.play_animation = false
        }
    }
}
