module conservatory

require building_base
require building_config

[building(type=conservatory)]
struct Conservatory : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 3
            cost = (20, 50, 90, 150, 200)
            laborers = 8
            fire_risk = 4
            damage_risk = 2
            city_sound = "conservatory"
            labor_category = LaborCategory.entertainment
            overlay = Overlay.entertainment
            min_houses_coverage = 50
            info_sound = "Wavs/music_school.wav"

            meta { text_id = 75; help_link = "message_building_trading_centers" }
            flags { draw_normal_anim = true }
            desirability { value = -3; step = 1; step_size = 1; radius = 3 }

            animations {
                Anim preview { pack = Pack.general; id = 51 }
                Anim base { pack = Pack.general; id = 51 }
                Anim work { pos = (52, -18); pack = Pack.spr_ambient; id = 10; max_frames = 11; duration = 4 }
            }

            conservatory {
                spawn_interval = 10
            }
        }
    }
}
