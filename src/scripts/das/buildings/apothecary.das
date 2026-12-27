module apothecary

require service
require building_config
require ../figures/walker_actions.das

struct Config {
    spawn_delays : int[5] = fixed_array(3, 7, 15, 29, 44)
}

let settings = Config()

[building(type=apothecary)]
struct Apothecary : AnimatedServiceBuilding {
    function config(var p : building_static_params) {
        p {
            building_size = 1
            cost = (6, 24, 30, 36, 45)
            laborers = 5
            fire_risk = (4, 17, 20, 24, 30)
            damage_risk = 0
            labor_category = LaborCategory.water_health
            overlay = Overlay.apothecary
            city_sound = "apothecary"
            min_houses_coverage = 50
            max_serve_clients = 100
            info_sound = "Wavs/apothecary.wav"

            meta { text_id = 81; help_link = "message_building_apothecary" }
            flags { draw_normal_anim = true }
            desirability { value = 1; step = 1; step_size = -1; radius = 1 }

            animations {
                Anim preview { pack = Pack.general; id = 68 }
                Anim base { pack = Pack.general; id = 68 }
                Anim work { pos = (25, -35); pack = Pack.general; id = 68; offset = 1; max_frames = 11 }
            }
        }
    }

    function spawn_figure() {
        self.spawn_service_walker(FigureType.herbalist, int(HerbalistAction.roaming), settings.spawn_delays)
    }
}
