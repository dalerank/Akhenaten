module weaponsmith

require workshop
require building_config

[building(type=weaponsmith)]
struct Weaponsmith : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        p {
            cost = (24, 40, 80, 120, 150)
            laborers = 12
            fire_risk = 4
            damage_risk = 2
            labor_category = LaborCategory.military
            info_sound = "Wavs/weapon.wav"
            info_advisors = [Advisor.labor, Advisor.military]
            city_sound = "weapons_workshop"

            meta { text_id = 124; help_link = "message_building_weapongsmith_and_chariot_maker" }
            desirability { value = -3; step = 1; step_size = 1; radius = 3 }
            input { resource = Resource.copper }
            output { resource = Resource.weapons }

            animations {
                Anim preview { pack = Pack.general; id = 123 }
                Anim base { pack = Pack.general; id = 123 }
                Anim work {
                    pos = (57, -16)
                    pack = Pack.general
                    id = 123
                    offset = 1
                    max_frames = 20
                    duration = 5
                    can_reverse = true
                }
            }

            overlay_anims {
                OverlayAnim copper {
                    pos = (93, 0)
                    pack = Pack.general
                    id = 203
                    resource = Resource.copper
                    max_count = 2
                    default_active = true
                }
            }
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
