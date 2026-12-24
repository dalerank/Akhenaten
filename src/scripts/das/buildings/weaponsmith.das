module weaponsmith

require workshop
require building_config

[building(type=weaponsmith)]
struct Weaponsmith : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 123)
            animations.base = Anim(pack = Pack.general, id = 123)
            animations.work = Anim(pos = int2(57, -16), pack = Pack.general, id = 123, offset = 1, max_frames = 20, duration = 5, can_reverse = true)
            overlay_anims.copper = OverlayAnim(pos = int2(93, 0), pack = Pack.general, id = 203, resource = Resource.copper, max_count = 2, default_active = true)
            input.resource = Resource.copper
            output.resource = Resource.weapons
            labor_category = LaborCategory.military
            meta.text_id = 124
            meta.help_link = "message_building_weapongsmith_and_chariot_maker"
            info_sound = "Wavs/weapon.wav"
            info_advisors.set(int(Advisor.labor), int(Advisor.military))
            city_sound = "weapons_workshop"
            cost.set(24, 40, 80, 120, 150)
            desirability.value.set(-3)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(3)
            laborers.set(12)
            fire_risk.set(4)
            damage_risk.set(2)
        }
    }

    function on_place_checks() {
        if (count_active_industry(Resource.copper) > 0 || yards_stored(Resource.copper) >= 100) {
            return
        }
        show_construction_warning("#building_needs_copper_ore")
        if (!can_produce_resource(Resource.copper)) {
            show_construction_warning("#build_copper_mine")
        }
        if (!can_import_resource(Resource.copper)) {
            show_construction_warning("#setup_trade_route_to_import")
        }
        if (!is_import_ordered(Resource.copper)) {
            show_construction_warning("#overseer_of_commerce_to_import")
        }
    }
}
