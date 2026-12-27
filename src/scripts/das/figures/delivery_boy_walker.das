module delivery_boy_walker

require service_walker
require figure_config

struct Config {
    work_phrase_percent : int = 45
}

let settings = Config()

[figure(type=delivery_boy)]
struct DeliveryBoyWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.bazaar_access
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads

            animations {
                Anim walk { pack = Pack.spr_main; id = 9; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 10; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.delivery_boy) }
            }

            sounds {
                Sound marketboy_these_baskets_are_too_heavy { file = "marketboy_e01.wav"; text = "#marketboy_these_baskets_are_too_heavy" }
                Sound marketboy_bossy_lady_makes_me_carry_goods { file = "marketboy_e02.wav"; text = "#marketboy_bossy_lady_makes_me_carry_goods" }
                Sound marketboy_one_day_ill_run_the_bazaar { file = "marketboy_e03.wav"; text = "#marketboy_one_day_ill_run_the_bazaar" }
                Sound marketboy_runaway { file = "marketboy_runaway.wav"; text = "#marketboy_runaway" }
                Sound marketboy_disease_risk { file = "marketboy_disease_risk.wav"; text = "#marketboy_disease_risk" }
                Sound marketboy_no_food_in_city { file = "marketboy_no_food_in_city.wav"; text = "#marketboy_no_food_in_city" }
                Sound marketboy_city_have_no_army { file = "marketboy_city_have_no_army.wav"; text = "#marketboy_city_have_no_army" }
                Sound marketboy_need_workers { file = "marketboy_need_workers.wav"; text = "#marketboy_need_workers" }
                Sound marketboy_gods_are_angry { file = "marketboy_gods_are_angry.wav"; text = "#marketboy_gods_are_angry" }
                Sound marketboy_city_is_bad { file = "marketboy_city_is_bad.wav"; text = "#marketboy_city_is_bad" }
                Sound marketboy_much_unemployment { file = "marketboy_much_unemployment.wav"; text = "#marketboy_much_unemployment" }
                Sound marketboy_low_entertainment { file = "marketboy_low_entertainment.wav"; text = "#marketboy_low_entertainment" }
                Sound marketboy_city_is_good { file = "marketboy_city_is_good.wav"; text = "#marketboy_city_is_good" }
                Sound marketboy_city_is_amazing { file = "marketboy_city_is_amazing.wav"; text = "#marketboy_city_is_amazing" }
            }
        }
    }

    function work_phrase_key() : string {
        var keys : array<string>
        keys.push("marketboy_these_baskets_are_too_heavy")
        keys.push("marketboy_bossy_lady_makes_me_carry_goods")
        keys.push("marketboy_one_day_ill_run_the_bazaar")
        return keys.pick("")
    }

    function phrase_key() : string {
        if (int(f.action_state) == ACTION_FOLLOWER_RUNAWAY) {
            return "marketboy_runaway"
        }
        if (crt_random(100) < settings.work_phrase_percent) {
            return self.work_phrase_key()
        }
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(city().health < 30, "marketboy_disease_risk")
        keys.add_if(mood_is(LowMoodReason.no_food), "marketboy_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "marketboy_much_unemployment")
        keys.add_if(no_army(), "marketboy_city_have_no_army")
        keys.add_if(need_workers(), "marketboy_need_workers")
        keys.add_if(gods_are_angry(), "marketboy_gods_are_angry")
        keys.add_if(low_reputation(), "marketboy_city_is_bad")
        keys.add_if(low_entertainment(), "marketboy_low_entertainment")
        keys.add_if(sentiment > 50, "marketboy_city_is_good")
        keys.add_if(sentiment > 90, "marketboy_city_is_amazing")
        return empty(keys) ? self.work_phrase_key() : keys.pick("")
    }
}
