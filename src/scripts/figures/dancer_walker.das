module dancer_walker

require entertainer
require figure_config

[figure(type=dancer)]
struct DancerWalker : Entertainer {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.pavilion
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.roads
            max_roam_length = 512
            permission = Permission.entertainer

            animations {
                Anim walk { pack = Pack.spr_main; id = 128; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 129; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.dancer) }
            }

            sounds {
                Sound dancer_i_like_festivals { file = "dancer_e01.wav"; text = "#dancer_i_like_festivals" }
                Sound dancer_desease_can_start_at_any_moment { file = "dancer_g01.wav"; text = "#dancer_desease_can_start_at_any_moment" }
                Sound dancer_no_food_in_city { file = "dancer_g02.wav"; text = "#dancer_no_food_in_city" }
                Sound dancer_city_not_safety_workers_leaving { file = "dancer_g03.wav"; text = "#dancer_city_not_safety_workers_leaving" }
                Sound dancer_need_workers { file = "dancer_g04.wav"; text = "#dancer_need_workers" }
                Sound dancer_gods_are_angry { file = "dancer_g05.wav"; text = "#dancer_gods_are_angry" }
                Sound dancer_city_is_bad { file = "dancer_g06.wav"; text = "#dancer_city_is_bad" }
                Sound dancer_much_unemployments { file = "dancer_g07.wav"; text = "#dancer_much_unemployments" }
                Sound dancer_salary_too_low { file = "dancer_g08.wav"; text = "#dancer_salary_too_low" }
                Sound dancer_city_is_good { file = "dancer_g09.wav"; text = "#dancer_city_is_good" }
                Sound dancer_city_is_amazing { file = "dancer_g10.wav"; text = "#dancer_city_is_amazing" }
            }
        }
    }

    function venues() : BuildingType[3] {
        return fixed_array(BuildingType.pavillion, BuildingType.none, BuildingType.none)
    }

    function add_show(var show : EntertainmentData) {
        show.dancer_visited = uint8(entertainer_settings.show_days)
    }

    function provide_service() : int {
        return f.cover_inhabited_houses(HouseCoverage.pavilion_dancer)
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(festival_was_near(), "dancer_i_like_festivals")
        keys.add_if(city().health < 20, "dancer_desease_can_start_at_any_moment")
        keys.add_if(mood_is(LowMoodReason.no_food), "dancer_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.low_wages), "dancer_salary_too_low")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "dancer_much_unemployments")
        keys.add_if(no_army(), "dancer_city_not_safety_workers_leaving")
        keys.add_if(need_workers(), "dancer_need_workers")
        keys.add_if(gods_are_angry(), "dancer_gods_are_angry")
        keys.add_if(low_reputation(), "dancer_city_is_bad")
        keys.add_if(sentiment > 50, "dancer_city_is_good")
        keys.add_if(sentiment > 90, "dancer_city_is_amazing")
        return keys.pick("dancer_city_is_good")
    }
}
