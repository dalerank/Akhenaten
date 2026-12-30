module academy

require service
require building_config

[building(type=academy)]
struct Academy : ServiceBuilding {
    function config(var p : building_static_params) {
        p {
            building_size = 2
            cost = (200, 250, 300, 400, 500)
            laborers = 20
            fire_risk = 4
            damage_risk = 1
            labor_category = LaborCategory.education
            overlay = Overlay.education
            min_houses_coverage = 50
            max_service = 100

            flags { draw_normal_anim = true; work_anim = true }
            desirability { value = -3; step = 1; step_size = 1; radius = 3 }

            animations {
                Anim preview { pack = Pack.general; id = 44 }
                Anim base { pack = Pack.general; id = 44 }
                Anim work { pos = (36, -4); pack = Pack.general; id = 44; offset = 1; max_frames = 18 }
            }
        }
    }

    function spawn_figure() {
        self.spawn_roamer(FigureType.academy_scriber, int(RoamerAction.roaming))
    }
}
