module apothecary

require service
require building_config

struct Config {
    spawn_delays : int[5] = fixed_array(3, 7, 15, 29, 44)
}

let settings = Config()

[building(type=apothecary)]
struct Apothecary : ServiceBuilding {
    function override config(var p : building_static_params) {
        with (p) {
            animations.add("preview", Anim(pack = Pack.general, id = 68))
            animations.add("base", Anim(pack = Pack.general, id = 68))
            animations.add("work", Anim(pos = int2(25, -35), pack = Pack.general, id = 68, offset = 1, max_frames = 11))
            labor_category = LaborCategory.water_health
            overlay = Overlay.apothecary
            city_sound = "apothecary"
            min_houses_coverage = 50
            max_serve_clients = 100
            meta.text_id = 81
            meta.help_link = "message_building_apothecary"
            info_sound = "Wavs/apothecary.wav"
            building_size = 1
            cost.set(6, 24, 30, 36, 45)
            desirability.value.set(1)
            desirability.step.set(1)
            desirability.step_size.set(-1)
            desirability.radius.set(1)
            laborers.set(5)
            fire_risk.set(4, 17, 20, 24, 30)
            damage_risk.set(0)
            flags.draw_normal_anim = true
        }
    }

    function override spawn_figure() {
        self.spawn_service_walker(FigureType.herbalist, int(HerbalistAction.roaming), settings.spawn_delays)
    }

    function override update_graphic() {
        b.base_update_graphic()
        b.set_animation(b.play_animation ? "work" : "none")
    }
}
