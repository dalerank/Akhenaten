module weaver_workshop

require workshop
require building_config

[building(type=weaver_workshop)]
struct WeaverWorkshop : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        p {
            cost = (16, 30, 50, 100, 150)
            laborers = 12
            fire_risk = 4
            damage_risk = 3
            labor_category = LaborCategory.industry_commerce
            info_sound = "Wavs/weaver.wav"
            info_advisors = [Advisor.labor]
            city_sound = "weaver_workshop"

            meta { text_id = 123; help_link = "message_building_weaver" }
            desirability { value = -3; step = 1; step_size = 1; radius = 3 }
            input { resource = Resource.flax }
            output { resource = Resource.linen }

            animations {
                Anim preview { pack = Pack.general; id = 122 }
                Anim base { pack = Pack.general; id = 122 }
                Anim work { pos = (19, -39); pack = Pack.general; id = 122; offset = 1; max_frames = 12; duration = 4 }
            }

            overlay_anims {
                OverlayAnim flax {
                    pos = (45, 3)
                    pack = Pack.general
                    id = 206
                    resource = Resource.flax
                    max_count = 2
                    default_active = true
                }
            }
        }
    }

    function produce_uptick_per_day() {
        b.base_produce_uptick_per_day()
        b.produce_uptick += self.ptah_complex_bonus()
    }
}
