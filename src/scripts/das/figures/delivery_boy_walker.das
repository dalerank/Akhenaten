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
        with (p) {
            overlay = Overlay.bazaar_access
            animations.walk = Anim(pack = Pack.spr_main, id = 9, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 10, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.delivery_boy))
            sounds.marketboy_these_baskets_are_too_heavy = Sound(file = "marketboy_e01.wav", text = "#marketboy_these_baskets_are_too_heavy")
            sounds.marketboy_bossy_lady_makes_me_carry_goods = Sound(file = "marketboy_e02.wav", text = "#marketboy_bossy_lady_makes_me_carry_goods")
            sounds.marketboy_one_day_ill_run_the_bazaar = Sound(file = "marketboy_e03.wav", text = "#marketboy_one_day_ill_run_the_bazaar")
            sounds.marketboy_runaway = Sound(file = "marketboy_runaway.wav", text = "#marketboy_runaway")
            sounds.marketboy_disease_risk = Sound(file = "marketboy_disease_risk.wav", text = "#marketboy_disease_risk")
            sounds.marketboy_no_food_in_city = Sound(file = "marketboy_no_food_in_city.wav", text = "#marketboy_no_food_in_city")
            sounds.marketboy_city_have_no_army = Sound(file = "marketboy_city_have_no_army.wav", text = "#marketboy_city_have_no_army")
            sounds.marketboy_need_workers = Sound(file = "marketboy_need_workers.wav", text = "#marketboy_need_workers")
            sounds.marketboy_gods_are_angry = Sound(file = "marketboy_gods_are_angry.wav", text = "#marketboy_gods_are_angry")
            sounds.marketboy_city_is_bad = Sound(file = "marketboy_city_is_bad.wav", text = "#marketboy_city_is_bad")
            sounds.marketboy_much_unemployment = Sound(file = "marketboy_much_unemployment.wav", text = "#marketboy_much_unemployment")
            sounds.marketboy_low_entertainment = Sound(file = "marketboy_low_entertainment.wav", text = "#marketboy_low_entertainment")
            sounds.marketboy_city_is_good = Sound(file = "marketboy_city_is_good.wav", text = "#marketboy_city_is_good")
            sounds.marketboy_city_is_amazing = Sound(file = "marketboy_city_is_amazing.wav", text = "#marketboy_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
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
