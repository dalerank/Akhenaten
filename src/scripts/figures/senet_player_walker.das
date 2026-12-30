module senet_player_walker

require entertainer
require figure_config

[figure(type=senet_player)]
struct SenetPlayerWalker : Entertainer {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.senet_house
            category = FigureCategory.citizen
            max_damage = 20
            max_roam_length = 640
            permission = Permission.entertainer

            animations {
                Anim walk { pack = Pack.spr_main; id = 132; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 133; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.senet_player) }
            }

            sounds {
                Sound senet_i_like_festivals { file = "senet_e01.wav"; text = "#senet_i_like_festivals" }
                Sound senet_disease_in_city { file = "senet_g01.wav"; text = "#senet_disease_in_city" }
                Sound senet_city_low_sentiment { file = "senet_g02.wav"; text = "#senet_city_low_sentiment" }
                Sound senet_city_not_safety_workers_leaving { file = "senet_g03.wav"; text = "#senet_city_not_safety_workers_leaving" }
                Sound senet_salary_too_low { file = "senet_g04.wav"; text = "#senet_salary_too_low" }
                Sound senet_gods_are_angry { file = "senet_g05.wav"; text = "#senet_gods_are_angry" }
                Sound senet_city_verylow_sentiment { file = "senet_g06.wav"; text = "#senet_city_verylow_sentiment" }
                Sound senet_much_unemployments { file = "senet_g07.wav"; text = "#senet_much_unemployments" }
                Sound senet_low_entertainment { file = "senet_g08.wav"; text = "#senet_low_entertainment" }
                Sound senet_city_is_good { file = "senet_g09.wav"; text = "#senet_city_is_good" }
                Sound senet_city_is_amazing { file = "senet_g10.wav"; text = "#senet_city_is_amazing" }
            }
        }
    }

    function venues() : BuildingType[3] {
        return fixed_array(BuildingType.senet_house, BuildingType.none, BuildingType.none)
    }

    function add_show(var show : EntertainmentData) {
        show.juggler_visited = uint8(entertainer_settings.show_days)
    }

    function provide_service() : int {
        return f.cover_all_houses(HouseCoverage.senet_player)
    }

    function phrase_key() : string {
        if (city().invading_enemies > 0) {
            return "senet_city_not_safety_workers_leaving"
        }
        if (city().health < 20) {
            return "senet_disease_in_city"
        }
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(festival_was_near(), "senet_i_like_festivals")
        keys.add_if(sentiment < 20, "senet_city_verylow_sentiment")
        keys.add_if(sentiment < 30, "senet_city_low_sentiment")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "senet_much_unemployments")
        keys.add_if(mood_is(LowMoodReason.low_wages), "senet_salary_too_low")
        keys.add_if(gods_are_angry(), "senet_gods_are_angry")
        keys.add_if(low_entertainment(), "senet_low_entertainment")
        keys.add_if(sentiment > 40, "senet_city_is_good")
        keys.add_if(sentiment > 90, "senet_city_is_amazing")
        return keys.pick("senet_city_is_good")
    }
}
