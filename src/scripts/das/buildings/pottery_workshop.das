module pottery_workshop

require workshop
require building_config

[building(type=pottery_workshop)]
struct PotteryWorkshop : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        p {
            cost = (12, 20, 30, 40, 50)
            laborers = 12
            fire_risk = 4
            damage_risk = 3
            production_rate = 40
            production_rate_dcy = (100, 80, 70, 60, 50)
            labor_category = LaborCategory.industry_commerce
            info_sound = "Wavs/pottery.wav"
            info_advisors = [Advisor.labor]
            city_sound = "pottery_workshop"

            meta { text_id = 126; help_link = "message_potter_history" }
            desirability { value = -4; step = 1; step_size = 1; radius = 4 }
            input { resource = Resource.clay }
            output { resource = Resource.pottery }

            animations {
                Anim preview { pos = (-1, -1); pack = Pack.general; id = 125 }
                Anim base { pos = (-1, -1); pack = Pack.general; id = 125 }
                Anim work { pos = (36, -4); pack = Pack.general; id = 125; offset = 1; max_frames = 18; duration = 12 }
            }

            overlay_anims {
                OverlayAnim clay {
                    pos = (60, 30)
                    pack = Pack.general
                    id = 205
                    offset = 9
                    resource = Resource.clay
                    stack = true
                    step = (5, -5)
                    max_count = 8
                    default_active = true
                }
            }
        }
    }
}
