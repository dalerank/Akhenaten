module juggler_school

require service
require building_config

struct Config {
    spawn_delays : int[5] = fixed_array(3, 7, 15, 29, 44)
}

let settings = Config()

[building(type=juggler_school)]
struct JugglerSchool : ServiceBuilding {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 46)
            animations.base = Anim(pack = Pack.general, id = 46)
            animations.work = Anim(pos = int2(33, -38), pack = Pack.general, id = 46, offset = 1, max_frames = 14, duration = 3)
            meta.text_id = 77
            meta.help_link = "message_building_trading_centers"
            info_sound = "Wavs/juggler_school.wav"
            overlay = Overlay.booth
            city_sound = "juggler_school"
            building_size = 2
            min_houses_coverage = 50
            cost.set(10, 20, 50, 100, 200)
            desirability.value.set(-3)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(3)
            laborers.set(5)
            fire_risk.set(4)
            damage_risk.set(2)
            flags.is_entertainment = true
            flags.draw_normal_anim = true
            flags.work_anim = true
        }
    }

    function one_juggler_is_out() : bool {
        return game_feature("gameplay_juggler_school_one_walker") && b.figures_count(FigureType.juggler) > 0
    }

    function spawn_figure() {
        b.check_labor_problem()
        if (!b.has_road_access) {
            return
        }
        b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        let workers = b.worker_percentage
        if (self.one_juggler_is_out() || workers < 1 || !self.spawn_day_passed(by_workers(settings.spawn_delays, workers))) {
            return
        }
        b.figure_spawn_delay = 0
        self.send_juggler()
    }

    function send_juggler() {
        let venue = b.venue_destination(FigureType.juggler, BuildingType.pavillion, BuildingType.bandstand,
            BuildingType.booth)
        if (venue > 0) {
            b.create_figure_to(FigureType.juggler, venue, int(EntertainerAction.going_to_venue), BuildingSlot.juggler)
        } else {
            b.create_roaming_figure(FigureType.juggler, int(EntertainerAction.at_school_created), BuildingSlot.juggler)
        }
    }
}
