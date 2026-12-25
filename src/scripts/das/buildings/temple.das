module temple

require service public
require building_config public

struct Config {
    spawn_delays : int[5] = fixed_array(3, 7, 10, 15, 20)
}

let settings = Config()

struct Temple : ServiceBuilding {
    function temple_config(var p : building_static_params) {
        with (p) {
            labor_category = LaborCategory.religion
            min_houses_coverage = 50
            meta.help_link = "message_building_shrine_and_temple"
            building_size = 3
            cost.set(30, 120, 150, 180, 225)
            desirability.value.set(6)
            desirability.step.set(2)
            desirability.step_size.set(-2)
            desirability.radius.set(6)
            laborers.set(8)
            fire_risk.set(0)
            damage_risk.set(10)
            flags.is_temple = true
            flags.is_religion = true
            flags.keeps_visitor_paths = true
            flags.draw_normal_anim = true
            flags.work_anim = true
        }
    }

    function spawn_figure() {
        if (b.is_main) {
            self.spawn_service_walker(FigureType.priest, int(RoamerAction.roaming), settings.spawn_delays)
        }
    }
}
