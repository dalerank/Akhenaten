module dance_school

require entertainment
require building_config

struct Config {
    min_houses : int = 50
    delay_reduction : int = 30
}

let settings = Config()

function percentage(value, total : int) : int {
    return total == 0 ? 0 : 100 * value / total
}

[building(type=dance_school)]
struct DanceSchool : Entertainment {
    function config(var p : building_static_params) {
        p {
            building_size = 4
            cost = (30, 50, 100, 150, 200)
            laborers = 10
            fire_risk = 4
            damage_risk = 2
            city_sound = "dance_school"
            overlay = Overlay.entertainment
            min_houses_coverage = 50
            info_sound = "Wavs/dance_school.wav"

            meta { text_id = 76; help_link = "message_building_trading_centers" }
            flags { is_entertainment = true; draw_normal_anim = true; work_anim = true }
            desirability { value = -3; step = 1; step_size = 1; radius = 3 }

            animations {
                Anim preview { pack = Pack.general; id = 52 }
                Anim base { pack = Pack.general; id = 52 }
                Anim work {
                    pos = (104, 0)
                    pack = Pack.spr_ambient
                    id = 6
                    max_frames = 35
                    duration = 2
                    internal_offset = true
                }
            }
        }
    }

    function conservatories_help() : bool {
        return game_feature("gameplay_conservatory_helps_dance_school")
    }

    function on_tick(refresh_only : int) {
        b.base_on_tick(refresh_only)
        var school = b.entertainment()
        if (int(school.conservatory_help) > 0 && self.conservatories_help()) {
            school.conservatory_help = uint8(int(school.conservatory_help) - 1)
        }
    }

    function spawn_delay() : int {
        let delay = b.figure_spawn_timer()
        let help = int(b.entertainment().conservatory_help)
        if (delay > 0 && help > 0 && self.conservatories_help()) {
            return percentage(delay, percentage(settings.delay_reduction, 100 - help))
        }
        return delay
    }

    function spawn_figure() {
        b.check_labor_problem()
        if (!b.has_road_access) {
            return
        }
        if (b.is_main) {
            b.common_spawn_labor_seeker(settings.min_houses)
        }
        if (b.has_figure(BuildingSlot.service) || b.figure_spawn_timer() == -1) {
            return
        }
        let delay = self.spawn_delay()
        b.figure_spawn_delay += 1
        if (b.figure_spawn_delay > delay) {
            b.figure_spawn_delay = 0
            self.send_dancer()
        }
    }

    function send_dancer() {
        let venue = b.venue_destination(FigureType.dancer, BuildingType.pavillion, BuildingType.none, BuildingType.none)
        if (venue > 0) {
            b.create_figure_to(FigureType.dancer, venue, int(EntertainerAction.going_to_venue), BuildingSlot.service)
        } elif (b.common_spawn_figure_trigger(int(b.params().min_houses_coverage), BuildingSlot.service)) {
            b.create_roaming_figure(FigureType.dancer, int(EntertainerAction.at_school_created), BuildingSlot.service)
        }
    }
}
