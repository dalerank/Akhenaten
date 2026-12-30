module papyrus_workshop

require workshop
require building_config

[building(type=papyrus_workshop)]
struct PapyrusWorkshop : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        p {
            cost = (20, 30, 50, 100, 200)
            laborers = 12
            fire_risk = 4
            damage_risk = 2
            progress_max = 400
            production_rate = 50
            production_rate_dcy = (100, 80, 70, 60, 50)
            labor_category = LaborCategory.industry_commerce
            info_sound = "Wavs/paper.wav"
            info_advisors = [Advisor.labor]

            meta { text_id = 190; help_link = "message_building_papyrus_maker" }
            desirability { value = -4; step = 1; step_size = 1; radius = 4 }
            input { resource = Resource.reeds }
            output { resource = Resource.papyrus }

            animations {
                Anim preview { pack = Pack.general; id = 44 }
                Anim base { pack = Pack.general; id = 44 }
                Anim work { pos = (7, -10); pack = Pack.general; id = 44; offset = 1; max_frames = 10; duration = 4 }
            }

            overlay_anims {
                OverlayAnim reeds {
                    pos = (35, 4)
                    pack = Pack.general
                    id = 206
                    resource = Resource.reeds
                    max_count = 2
                    default_active = true
                }
            }
        }
    }
}
