module conservatory

require entertainment
require building_config
require venue_search
require ../figures/walker_actions.das

struct Config {
    min_houses : int = 50
    min_workers : int = 50
    days_between_musicians : int = 10
    months_between_square_shows : int = 2
}

let settings = Config()

[building(type=conservatory)]
struct Conservatory : Entertainment {
    function config(var p : building_static_params) {
        p {
            building_size = 3
            cost = (20, 50, 90, 150, 200)
            laborers = 8
            fire_risk = 4
            damage_risk = 2
            city_sound = "conservatory"
            labor_category = LaborCategory.entertainment
            overlay = Overlay.entertainment
            min_houses_coverage = 50
            info_sound = "Wavs/music_school.wav"

            meta { text_id = 75; help_link = "message_building_trading_centers" }
            flags { draw_normal_anim = true }
            desirability { value = -3; step = 1; step_size = 1; radius = 3 }

            animations {
                Anim preview { pack = Pack.general; id = 51 }
                Anim base { pack = Pack.general; id = 51 }
                Anim work { pos = (52, -18); pack = Pack.spr_ambient; id = 10; max_frames = 11; duration = 4 }
            }
        }
    }

    function update_day() {
        b.base_update_day()
        var school = b.entertainment()
        if (int(school.spawned_entertainer_days) > 0) {
            school.spawned_entertainer_days = uint8(int(school.spawned_entertainer_days) - 1)
        }
    }

    function update_month() {
        b.base_update_month()
        var school = b.entertainment()
        school.spawned_special_figure = false
        self.send_to_festival_square()
    }

    function send_to_festival_square() {
        var school = b.entertainment()
        let months = int(school.months_until_square_send)
        if (months > 1) {
            school.months_until_square_send = uint8(months - 1)
            return
        }
        school.months_until_square_send = uint8(settings.months_between_square_shows)
        let site = festival_square_tile()
        if (!site.valid || !b.has_road_access || b.worker_percentage == 0) {
            return
        }
        let square = site.building
        if (square != null && square.valid && square.building_type == BuildingType.festival_square && square.touches_road) {
            b.create_figure_to(FigureType.musician, int(square.id), int(EntertainerAction.going_to_square),
                BuildingSlot.governor)
        }
    }

    function spawn_figure() {
        if (!b.common_spawn_figure_trigger(settings.min_houses, BuildingSlot.service)) {
            return
        }
        if (int(b.entertainment().spawned_entertainer_days) > 0 || self.send_to_dance_school()) {
            return
        }
        let venue = find_venue(b.road_access, FigureType.musician,
            fixed_array(BuildingType.pavillion, BuildingType.bandstand))
        if (venue > 0) {
            self.send_musician(venue)
        } elif (b.common_spawn_figure_trigger(int(b.params().min_houses_coverage), BuildingSlot.service)) {
            b.create_roaming_figure(FigureType.musician, int(EntertainerAction.at_school_created), BuildingSlot.service)
        }
    }

    function send_musician(destination : int) {
        b.create_figure_to(FigureType.musician, destination, int(EntertainerAction.going_to_venue),
            BuildingSlot.service)
        var school = b.entertainment()
        school.spawned_entertainer_days = uint8(settings.days_between_musicians)
    }

    function send_to_dance_school() : bool {
        var school = b.entertainment()
        if (!self.conservatories_help() || school.spawned_special_figure || b.worker_percentage <= settings.min_workers) {
            return false
        }
        let destination = self.dance_school_to_help()
        if (destination == 0) {
            return false
        }
        self.send_musician(destination)
        school.spawned_special_figure = true
        return true
    }

    function dance_school_to_help() : int {
        var found = 0
        var least_help = 255
        var least_distance = 10000
        each_building(BuildingType.dance_school, $(var school : Building) {
            if (!school.touches_road || int(school.distance_from_entry) <= 0
                    || school.road_network_id != b.road_network_id) {
                return
            }
            let help = int(school.entertainment().conservatory_help)
            let distance = self.distance_to_school(school)
            if (help < least_help || (help == least_help && distance < least_distance)) {
                least_help = help
                least_distance = distance
                found = int(school.id)
            }
        })
        return found
    }

    function distance_to_school(school : Building) : int {
        let own = int(b.distance_from_entry)
        let detour = own == -1 ? 0 : abs(own - int(school.distance_from_entry))
        return detour + school.tile.distance_to(b.tile)
    }

    function update_graphic() {
        b.set_animation(b.worker_percentage > settings.min_workers && b.play_animation ? "work" : "none")
        b.base_update_graphic()
    }
}
