module bullfight_school

require entertainment
require building_config

[building(type=bullfight_school)]
struct BullfightSchool : Entertainment {
    function config(var p : building_static_params) {
        p {
            building_size = 2
            cost = (50, 80, 100, 150, 200)
            laborers = 15
            fire_risk = 4
            damage_risk = 3
            info_sound = "Wavs/bullfight_school.wav"

            meta { text_id = 78; help_link = "message_building_trading_centers" }
            flags { is_entertainment = true }
            desirability { value = -3; step = 1; step_size = 1; radius = 3 }

            animations {
                Anim preview { pack = Pack.custom }
                Anim base { pack = Pack.custom }
            }

            overlay_anims {
                OverlayAnim straw {
                    pos = (65, 3)
                    pack = Pack.general
                    id = 206
                    resource = Resource.straw
                    stack = true
                    step = (5, -5)
                    max_count = 8
                    default_active = true
                }
            }
        }
    }
}
