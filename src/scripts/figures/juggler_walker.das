module juggler_walker

require entertainer
require figure_config

[figure(type=juggler)]
struct JugglerWalker : Entertainer {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.booth
            category = FigureCategory.citizen
            max_damage = 20
            max_roam_length = 640
            permission = Permission.entertainer
            record_path = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 130; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 131; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.juggler) }
            }

            sounds {
                Sound juggler_i_like_festivals { file = "juggler_e01.wav"; text = "#juggler_i_like_festivals" }
                Sound juggler_disease_in_city { file = "juggler_g01.wav"; text = "#juggler_disease_in_city" }
                Sound juggler_city_low_sentiment { file = "juggler_g02.wav"; text = "#juggler_city_low_sentiment" }
                Sound juggler_city_not_safety_workers_leaving { file = "juggler_g03.wav"; text = "#juggler_city_not_safety_workers_leaving" }
                Sound juggler_salary_too_low { file = "juggler_g04.wav"; text = "#juggler_salary_too_low" }
                Sound juggler_gods_are_angry { file = "juggler_g05.wav"; text = "#juggler_gods_are_angry" }
                Sound juggler_city_verylow_sentiment { file = "juggler_g06.wav"; text = "#juggler_city_verylow_sentiment" }
                Sound juggler_much_unemployments { file = "juggler_g07.wav"; text = "#juggler_much_unemployments" }
                Sound juggler_low_entertainment { file = "juggler_g08.wav"; text = "#juggler_low_entertainment" }
                Sound juggler_city_is_good { file = "juggler_g09.wav"; text = "#juggler_city_is_good" }
                Sound juggler_city_is_amazing { file = "juggler_g10.wav"; text = "#juggler_city_is_amazing" }
            }
        }
    }

    function venues() : BuildingType[3] {
        return fixed_array(BuildingType.booth, BuildingType.bandstand, BuildingType.pavillion)
    }

    function add_show(var show : EntertainmentData) {
        show.juggler_visited = uint8(entertainer_settings.show_days)
    }

    function provide_service() : int {
        let home_type = f.home.building_type
        if (home_type == BuildingType.booth) {
            return f.cover_all_houses(HouseCoverage.booth_juggler)
        }
        if (home_type == BuildingType.bandstand) {
            return f.cover_inhabited_houses(HouseCoverage.bandstand_juggler)
        }
        return 0
    }

    function phrase_key() : string {
        if (city().invading_enemies > 0) {
            return "juggler_city_not_safety_workers_leaving"
        }
        if (city().health < 20) {
            return "juggler_disease_in_city"
        }
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(festival_was_near(), "juggler_i_like_festivals")
        keys.add_if(sentiment < 20, "juggler_city_verylow_sentiment")
        keys.add_if(sentiment < 30, "juggler_city_low_sentiment")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "juggler_much_unemployments")
        keys.add_if(mood_is(LowMoodReason.low_wages), "juggler_salary_too_low")
        keys.add_if(gods_are_angry(), "juggler_gods_are_angry")
        keys.add_if(low_entertainment(), "juggler_low_entertainment")
        keys.add_if(sentiment > 40, "juggler_city_is_good")
        keys.add_if(sentiment > 90, "juggler_city_is_amazing")
        return keys.pick("juggler_city_is_good")
    }
}
