module librarian_walker

require service_walker
require figure_config

struct Config {
    house_road_radius : int = 2
    default_max_residents : int = 1000
}

let settings = Config()

[figure(type=librarian)]
struct LibrarianWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.library
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384
            permission = Permission.education

            animations {
                Anim walk { pack = Pack.spr_main; id = 57; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 58; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.librarian) }
            }

            sounds {
                Sound library_read_about_festivals { file = "library_e01.wav"; text = "#library_read_about_festivals" }
                Sound library_people_are_sick { file = "library_g01.wav"; text = "#library_people_are_sick" }
                Sound library_no_food_in_city { file = "library_g02.wav"; text = "#library_no_food_in_city" }
                Sound library_defenses_are_weak { file = "library_g03.wav"; text = "#library_defenses_are_weak" }
                Sound library_need_more_workers { file = "library_g04.wav"; text = "#library_need_more_workers" }
                Sound library_gods_are_angry { file = "library_g05.wav"; text = "#library_gods_are_angry" }
                Sound library_reputation_is_low { file = "library_g06.wav"; text = "#library_reputation_is_low" }
                Sound library_high_unemployment { file = "library_g07.wav"; text = "#library_high_unemployment" }
                Sound library_low_entertainment { file = "library_g08.wav"; text = "#library_low_entertainment" }
                Sound library_city_is_ok { file = "library_g09.wav"; text = "#library_city_is_ok" }
                Sound library_city_is_amazing { file = "library_g10.wav"; text = "#library_city_is_amazing" }
            }
        }
    }

    function serve_with_cap() : int {
        let home = f.home
        if (!home.valid) {
            return 0
        }
        let cap = int(home.params().max_service)
        let max_residents = cap > 0 ? cap : settings.default_max_residents
        var residents = 0
        var houses = 0
        f.each_building_near($(var b : Building) {
            if (!b.is_house || !f.visit_house(b)) {
                return
            }
            let people = b.house_population
            if (residents >= max_residents || people <= 0) {
                return
            }
            if (!b.closest_road(settings.house_road_radius).valid) {
                return
            }
            b.set_house_coverage(HouseCoverage.library, FULL_COVERAGE)
            residents += people
            houses++
        })
        return houses
    }

    function provide_service() : int {
        if (game_feature("gameplay_change_library_service_cap")) {
            return self.serve_with_cap()
        }
        return f.cover_inhabited_houses(HouseCoverage.library)
    }

    function destroy() {
        f.forget_houses()
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        if (low_entertainment()) {
            keys.push("library_read_about_festivals")
            keys.push("library_low_entertainment")
        }
        keys.add_if(city().health < 40, "library_people_are_sick")
        keys.add_if(mood_is(LowMoodReason.no_food), "library_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "library_high_unemployment")
        keys.add_if(no_army(), "library_defenses_are_weak")
        keys.add_if(need_workers(), "library_need_more_workers")
        keys.add_if(gods_are_angry(), "library_gods_are_angry")
        keys.add_if(low_reputation(), "library_reputation_is_low")
        if (sentiment > 90) {
            keys.push("library_city_is_amazing")
        } elif (sentiment > 50) {
            keys.push("library_city_is_ok")
        }
        return keys.pick("library_city_is_ok")
    }
}
