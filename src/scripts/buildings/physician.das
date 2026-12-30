module physician

require service
require building_config
require ../figures/walker_actions.das

struct Config {
    spawn_delays : int[5] = fixed_array(3, 7, 15, 29, 44)
}

let settings = Config()

[building(type=physician)]
struct Physician : AnimatedServiceBuilding {
    function config(var p : building_static_params) {
        p {
            building_size = 2
            cost = (10, 40, 50, 60, 75)
            laborers = 8
            fire_risk = 3
            damage_risk = 3
            labor_category = LaborCategory.water_health
            overlay = Overlay.physician
            city_sound = "physician"
            min_houses_coverage = 50
            max_serve_clients = 1000
            info_sound = "Wavs/DOCTOR.WAV"

            meta { text_id = 83; help_link = "message_building_physician" }
            flags { draw_normal_anim = true }
            desirability { value = 2; step = 1; step_size = -1; radius = 2 }

            animations {
                Anim preview { pack = Pack.general; id = 70 }
                Anim base { pack = Pack.general; id = 70 }
                Anim work { pos = (60, -60); pack = Pack.general; id = 70; offset = 1; max_frames = 11 }
            }
        }
    }

    function spawn_figure() {
        self.spawn_service_walker(FigureType.physician, int(PhysicianAction.created), settings.spawn_delays)
    }

    function update_month() {
        b.base_update_month()
        b.residents_served_this_month = uint16(0)
    }
}
