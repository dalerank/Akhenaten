module magistrate_walker

require law_walker
require figure_config

struct Config {
    crime_reduction : int = 500
}

let settings = Config()

[figure(type=magistrate)]
struct MagistrateWalker : LawWalker {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.couthouse
            category = FigureCategory.citizen
            max_damage = 10
            attack_value = 0
            defense_value = 0
            terrain_usage = TerrainUsage.roads
            max_roam_length = 640

            meta { text_id = 210; help_link = "message_history_defensive_structures" }

            animations {
                Anim walk { pack = Pack.spr_main; id = 212; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 213; max_frames = 8; loop = false }
                Anim attack { pack = Pack.spr_main; id = 212; max_frames = 6 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.magistrate) }
            }

            sounds {
                Sound magistrate_i_hope_we_are_ready { file = "magistrate_e02.wav"; text = "#magistrate_i_hope_we_are_ready" }
                Sound magistrate_no_criminals_in_city { file = "magistrate_e03.wav"; text = "#magistrate_no_criminals_in_city" }
                Sound magistrate_all_good_in_city { file = "magistrate_e04.wav"; text = "#magistrate_all_good_in_city" }
                Sound magistrate_streets_still_arent_safety { file = "magistrate_e05.wav"; text = "#magistrate_streets_still_arent_safety" }
                Sound magistrate_disease_in_city { file = "magistrate_g01.wav"; text = "#magistrate_disease_in_city" }
                Sound magistrate_no_food_in_city { file = "magistrate_g02.wav"; text = "#magistrate_no_food_in_city" }
                Sound magistrate_city_not_safety { file = "magistrate_g03.wav"; text = "#magistrate_city_not_safety" }
                Sound magistrate_need_workers { file = "magistrate_g04.wav"; text = "#magistrate_need_workers" }
                Sound magistrate_gods_are_angry { file = "magistrate_g05.wav"; text = "#magistrate_gods_are_angry" }
                Sound magistrate_city_bad_reputation { file = "magistrate_g06.wav"; text = "#magistrate_city_bad_reputation" }
                Sound magistrate_much_unemployments { file = "magistrate_g07.wav"; text = "#magistrate_much_unemployments" }
                Sound magistrate_no_entertainment_need { file = "magistrate_g08.wav"; text = "#magistrate_no_entertainment_need" }
                Sound magistrate_city_not_bad { file = "magistrate_g09.wav"; text = "#magistrate_city_not_bad" }
                Sound magistrate_city_is_amazing { file = "magistrate_g10.wav"; text = "#magistrate_city_is_amazing" }
            }
        }
    }

    function provide_service() : int {
        let crime_seen = f.reduce_crime(settings.crime_reduction)
        f.cover_inhabited_houses(HouseCoverage.magistrate)
        f.min_max_seen = uint8(crime_seen)
        return 0
    }

    function phrase_key() : string {
        if (city().health < 40) {
            return "magistrate_disease_in_city"
        }
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(city().criminals <= 0, "magistrate_no_criminals_in_city")
        keys.add_if(mood_is(LowMoodReason.no_food), "magistrate_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "magistrate_much_unemployments")
        keys.add_if(no_army(), "magistrate_city_not_safety")
        keys.add_if(need_workers(), "magistrate_need_workers")
        keys.add_if(gods_are_angry(), "magistrate_gods_are_angry")
        keys.add_if(city().kingdom_rating < 10, "magistrate_city_bad_reputation")
        keys.add_if(city().houses_missing_more_entertainment > 0, "magistrate_no_entertainment_need")
        if (sentiment > 90) {
            keys.push("magistrate_city_is_amazing")
        } elif (sentiment > 30) {
            keys.push("magistrate_city_not_bad")
        }
        if (int(f.min_max_seen) > 60) {
            keys.push("magistrate_all_good_in_city")
        } else {
            keys.push("magistrate_streets_still_arent_safety")
        }
        keys.push("magistrate_i_hope_we_are_ready")
        return keys.pick("")
    }
}
