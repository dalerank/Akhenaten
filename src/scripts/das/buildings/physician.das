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
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 70)
            animations.base = Anim(pack = Pack.general, id = 70)
            animations.work = Anim(pos = int2(60, -60), pack = Pack.general, id = 70, offset = 1, max_frames = 11)
            labor_category = LaborCategory.water_health
            overlay = Overlay.physician
            city_sound = "physician"
            min_houses_coverage = 50
            max_serve_clients = 1000
            meta.text_id = 83
            meta.help_link = "message_building_physician"
            info_sound = "Wavs/DOCTOR.WAV"
            building_size = 2
            cost.set(10, 40, 50, 60, 75)
            desirability.value.set(2)
            desirability.step.set(1)
            desirability.step_size.set(-1)
            desirability.radius.set(2)
            laborers.set(8)
            fire_risk.set(3)
            damage_risk.set(3)
            flags.draw_normal_anim = true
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
