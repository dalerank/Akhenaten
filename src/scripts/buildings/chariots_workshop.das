module chariots_workshop

require workshop
require building_config

[building(type=chariots_workshop)]
struct ChariotsWorkshop : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        p {
            building_size = 4
            cost = (50, 200, 250, 300, 375)
            laborers = 30
            fire_risk = (4, 15, 20, 24, 30)
            damage_risk = 0
            production_rate = 20
            production_rate_dcy = (100, 80, 70, 60, 50)
            labor_category = LaborCategory.military
            info_sound = "Wavs/chariot.wav"
            info_advisors = [Advisor.military, Advisor.trade]
            city_sound = "chariots_workshop"

            meta { text_id = 185; help_link = "message_building_weapongsmith_and_chariot_maker" }
            desirability { value = -6; step = 1; step_size = 1; radius = 6 }
            input { resource = Resource.timber; resource_second = Resource.weapons }
            output { resource = Resource.chariots }

            animations {
                Anim preview { pack = Pack.general; id = 120 }
                Anim base { pack = Pack.general; id = 120 }
                Anim work { pos = (81, -31); pack = Pack.general; id = 120; offset = 1; max_frames = 11; duration = 5 }
            }

            overlay_anims {
                OverlayAnim timber {
                    pos = (166, -23)
                    pack = Pack.general
                    id = 202
                    resource = Resource.timber
                    max_count = 4
                    default_active = true
                }
                OverlayAnim weapons {
                    pos = (136, -8)
                    pack = Pack.general
                    id = 201
                    resource = Resource.weapons
                    max_count = 4
                    default_active = true
                }
            }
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
