module courthouse

require service
require building_config
require ../figures/walker_actions.das

[building(type=courthouse)]
struct Courthouse : AnimatedServiceBuilding {
    function config(var p : building_static_params) {
        p {
            building_size = 3
            cost = (30, 50, 100, 200, 400)
            laborers = 10
            fire_risk = 0
            damage_risk = 1
            labor_category = LaborCategory.infrastructure
            overlay = Overlay.couthouse
            min_houses_coverage = 100
            info_sound = "Wavs/court_r.wav"

            meta { text_id = 176; help_link = "message_building_courthouse" }
            flags { is_administration = true; draw_normal_anim = true }
            desirability { value = 8; step = 2; step_size = -2; radius = 3 }
            crime { value = -5; step = 1; step_size = -1; radius = 4 }

            animations {
                Anim preview { pack = Pack.general; id = 62 }
                Anim base { pack = Pack.general; id = 62 }
                Anim work { pos = (80, -80); pack = Pack.general; id = 62; offset = 1; max_frames = 11 }
            }
        }
    }

    function spawn_figure() {
        self.spawn_fast_service_walker(FigureType.magistrate, int(LawWalkerAction.created))
    }
}
