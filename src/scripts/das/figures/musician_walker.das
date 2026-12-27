module musician_walker

require entertainer
require figure_config

struct Config {
    dance_school_help : int = 100
}

let settings = Config()

[figure(type=musician)]
struct MusicianWalker : Entertainer {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.bandstand
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.roads
            max_roam_length = 512
            permission = Permission.entertainer

            animations {
                Anim walk { pack = Pack.spr_main; id = 191; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 192; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.musician) }
            }

            sounds {
                Sound musician_i_like_festivals { file = "musician_e01.wav"; text = "#musician_i_like_festivals" }
                Sound musician_city_heath_too_low { file = "musician_g01.wav"; text = "#musician_city_heath_too_low" }
                Sound musician_no_food_in_city { file = "musician_g02.wav"; text = "#musician_no_food_in_city" }
                Sound musician_city_not_safety_workers_leaving { file = "musician_g03.wav"; text = "#musician_city_not_safety_workers_leaving" }
                Sound musician_need_workers { file = "musician_g04.wav"; text = "#musician_need_workers" }
                Sound musician_gods_are_angry { file = "musician_g05.wav"; text = "#musician_gods_are_angry" }
                Sound musician_city_is_bad_reputation { file = "musician_g06.wav"; text = "#musician_city_is_bad_reputation" }
                Sound musician_much_unemployments { file = "musician_g07.wav"; text = "#musician_much_unemployments" }
                Sound musician_no_entertainment_need { file = "musician_g08.wav"; text = "#musician_no_entertainment_need" }
                Sound musician_city_not_bad { file = "musician_g09.wav"; text = "#musician_city_not_bad" }
                Sound musician_city_is_good { file = "musician_g10.wav"; text = "#musician_city_is_good" }
            }
        }
    }

    function venues() : BuildingType[3] {
        return fixed_array(BuildingType.bandstand, BuildingType.pavillion, BuildingType.none)
    }

    function add_show(var show : EntertainmentData) {
        show.musician_visited = uint8(entertainer_settings.show_days)
    }

    function provide_service() : int {
        var stage = self.show_stage()
        let stage_type = stage.building_type
        if (stage_type == BuildingType.bandstand) {
            return f.cover_inhabited_houses(HouseCoverage.bandstand_musician)
        }
        if (stage_type == BuildingType.pavillion) {
            return f.cover_inhabited_houses(HouseCoverage.pavilion_musician)
        }
        if (stage_type == BuildingType.dance_school && game_feature("gameplay_conservatory_helps_dance_school")) {
            stage.entertainment().conservatory_help = uint8(settings.dance_school_help)
        }
        return 0
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(festival_was_near(), "musician_i_like_festivals")
        keys.add_if(mood_is(LowMoodReason.no_food), "musician_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "musician_much_unemployments")
        keys.add_if(no_army(), "musician_city_not_safety_workers_leaving")
        keys.add_if(city().health < 40, "musician_city_heath_too_low")
        keys.add_if(need_workers(), "musician_need_workers")
        keys.add_if(gods_are_angry(), "musician_gods_are_angry")
        keys.add_if(sentiment < 30, "musician_city_is_bad_reputation")
        keys.add_if(city().houses_missing_more_entertainment == 0, "musician_no_entertainment_need")
        keys.push(sentiment < 50 ? "musician_city_not_bad" : "musician_city_is_good")
        return keys.pick("")
    }
}
