module paint_workshop

require workshop
require building_config

[building(type=paint_workshop)]
struct PaintWorkshop : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        p {
            cost = (20, 80, 100, 120, 150)
            laborers = 12
            fire_risk = 3
            damage_risk = 1
            min_houses_coverage = 50
            labor_category = LaborCategory.industry_commerce
            info_sound = "Wavs/paintmaker_r.wav"
            info_advisors = [Advisor.labor]
            city_sound = "paint_workshop"

            meta { text_id = 313; help_link = "message_mission_paint_maker" }
            desirability { value = -4; step = 1; step_size = 1; radius = 4 }
            input { resource = Resource.henna }
            output { resource = Resource.paint }

            animations {
                Anim preview { pack = Pack.expansion; id = 27 }
                Anim base { pack = Pack.expansion; id = 27 }
                Anim work { pos = (17, -14); pack = Pack.expansion; id = 27; offset = 1; max_frames = 10; duration = 4 }
            }

            overlay_anims {
                OverlayAnim henna {
                    pos = (45, 25)
                    pack = Pack.expansion
                    id = 30
                    resource = Resource.henna
                    max_count = 1
                    default_active = true
                }
            }
        }
    }

    function can_work() : bool {
        return b.stored_resource(Resource.henna) > 0
    }
}
