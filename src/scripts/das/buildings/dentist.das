module dentist

require service
require building_config

struct Config {
    spawn_delays : int[5] = fixed_array(3, 7, 15, 29, 44)
}

let settings = Config()

[building(type=dentist)]
struct Dentist : ServiceBuilding {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 67)
            animations.base = Anim(pack = Pack.general, id = 67)
            animations.work = Anim(pack = Pack.general, id = 67, offset = 1, max_frames = 12)
            labor_category = LaborCategory.water_health
            overlay = Overlay.dentist
            city_sound = "dentist"
            min_houses_coverage = 50
            max_serve_clients = 1000
            meta.text_id = 84
            meta.help_link = "message_building_dentist"
            info_sound = "Wavs/DOCTOR.WAV"
            building_size = 1
            cost.set(10, 40, 50, 60, 75)
            desirability.value.set(2)
            desirability.step.set(1)
            desirability.step_size.set(-1)
            desirability.radius.set(2)
            laborers.set(2)
            fire_risk.set(4, 15, 20, 24, 30)
            damage_risk.set(0)
            flags.draw_normal_anim = true
            flags.work_anim = true
        }
    }

    function spawn_figure() {
        self.spawn_service_walker(FigureType.dentist, int(RoamerAction.roaming), settings.spawn_delays)
    }
}
