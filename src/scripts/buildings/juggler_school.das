module juggler_school

require entertainment
require building_config
require venue_search

struct Config {
    spawn_delays : int[5] = fixed_array(3, 7, 15, 29, 44)
}

let settings = Config()

[building(type=juggler_school)]
struct JugglerSchool : Entertainment {
    function config(var p : building_static_params) {
        p {
            building_size = 2
            cost = (10, 20, 50, 100, 200)
            laborers = 5
            fire_risk = 4
            damage_risk = 2
            info_sound = "Wavs/juggler_school.wav"
            overlay = Overlay.booth
            city_sound = "juggler_school"
            min_houses_coverage = 50

            meta { text_id = 77; help_link = "message_building_trading_centers" }
            flags { is_entertainment = true; draw_normal_anim = true; work_anim = true }
            desirability { value = -3; step = 1; step_size = 1; radius = 3 }

            animations {
                Anim preview { pack = Pack.general; id = 46 }
                Anim base { pack = Pack.general; id = 46 }
                Anim work { pos = (33, -38); pack = Pack.general; id = 46; offset = 1; max_frames = 14; duration = 3 }
            }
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
        let venue = find_venue(b.road_access, FigureType.juggler,
            fixed_array(BuildingType.pavillion, BuildingType.bandstand, BuildingType.booth))
        if (venue > 0) {
            b.create_figure_to(FigureType.juggler, venue, int(EntertainerAction.going_to_venue), BuildingSlot.juggler)
        } else {
            b.create_roaming_figure(FigureType.juggler, int(EntertainerAction.at_school_created), BuildingSlot.juggler)
        }
    }
}
