module temple

require service public
require building_config public

struct Config {
    spawn_delays : int[5] = fixed_array(3, 7, 10, 15, 20)
}

let settings = Config()

struct Temple : ServiceBuilding {
    function temple_config(var p : building_static_params) {
        p {
            building_size = 3
            cost = (30, 120, 150, 180, 225)
            laborers = 8
            fire_risk = 0
            damage_risk = 10
            labor_category = LaborCategory.religion
            min_houses_coverage = 50

            meta { help_link = "message_building_shrine_and_temple" }
            flags {
                is_temple = true
                is_religion = true
                keeps_visitor_paths = true
                draw_normal_anim = true
                work_anim = true
            }
            desirability { value = 6; step = 2; step_size = -2; radius = 6 }
        }
    }

    function spawn_figure() {
        if (b.is_main) {
            self.spawn_service_walker(FigureType.priest, int(RoamerAction.roaming), settings.spawn_delays)
        }
    }
}
