module lamp_workshop

require workshop
require building_config

[building(type=lamp_workshop)]
struct LampWorkshop : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        p {
            cost = (20, 80, 100, 120, 150)
            laborers = 12
            fire_risk = (4, 15, 20, 24, 30)
            damage_risk = 0
            min_houses_coverage = 50
            labor_category = LaborCategory.industry_commerce
            info_sound = "Wavs/lampmaker_r.wav"
            info_advisors = [Advisor.labor]
            city_sound = "lamp_workshop"

            meta { text_id = 314; help_link = "message_building_lamp_maker" }
            desirability { value = -4; step = 1; step_size = 1; radius = 4 }
            input { resource = Resource.oil; resource_second = Resource.pottery }
            output { resource = Resource.lamps }

            animations {
                Anim preview { pack = Pack.expansion; id = 26 }
                Anim base { pack = Pack.expansion; id = 26 }
                Anim work {
                    pos = (10, -11)
                    pack = Pack.expansion
                    id = 26
                    offset = 1
                    max_frames = 9
                    duration = 6
                    can_reverse = true
                }
            }

            overlay_anims {
                OverlayAnim pottery {
                    pos = (50, 20)
                    pack = Pack.expansion
                    id = 28
                    resource = Resource.pottery
                    max_count = 1
                    default_active = true
                }
                OverlayAnim oil {
                    pos = (15, 8)
                    pack = Pack.expansion
                    id = 29
                    resource = Resource.oil
                    max_count = 1
                    default_active = true
                }
            }
        }
    }

    function can_work() : bool {
        return b.stored_resource(Resource.oil) > 0 && b.stored_resource(Resource.pottery) > 0
    }
}
