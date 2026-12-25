module robber_walker

require service_walker
require figure_config

[figure(type=robber)]
struct RobberWalker : ServiceWalker {
    function config(var p : figure_robber_static_params) {
        with (p) {
            overlay = Overlay.crime
            animations.walk = Anim(pack = Pack.spr_main, id = 32, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 33, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.robber))
            sounds.robber_maybe_stealing_will_get_attention = Sound(file = "thief_e01.wav", text = "#robber_maybe_stealing_will_get_attention")
            sounds.robber_i_take_what_i_want = Sound(file = "thief_e02.wav", text = "#robber_i_take_what_i_want")
            sounds.robber_more_profitable_than_other_jobs = Sound(file = "thief_e03.wav", text = "#robber_more_profitable_than_other_jobs")
            sounds.robber_take_take_take = Sound(file = "thief_e04.wav", text = "#robber_take_take_take")
            sounds.robber_tax_too_high = Sound(file = "robber_tax_too_high.wav", text = "#robber_tax_too_high")
            sounds.robber_wages_too_low = Sound(file = "robber_wages_too_low.wav", text = "#robber_wages_too_low")
            sounds.robber_no_jobs = Sound(file = "robber_no_jobs.wav", text = "#robber_no_jobs")
            sounds.robber_no_food_in_city = Sound(file = "robber_no_food_in_city.wav", text = "#robber_no_food_in_city")
            sounds.robber_city_have_no_army = Sound(file = "robber_city_have_no_army.wav", text = "#robber_city_have_no_army")
            sounds.robber_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.robber_gods_are_angry = Sound(file = "robber_gods_are_angry.wav", text = "#robber_gods_are_angry")
            sounds.robber_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.robber_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.robber_low_entertainment = Sound(file = "robber_low_entertainment.wav", text = "#robber_low_entertainment")
            sounds.robber_city_is_good = Sound(file = "robber_city_is_good.wav", text = "#robber_city_is_good")
            sounds.robber_city_is_amazing = Sound(file = "robber_city_is_amazing.wav", text = "#robber_city_is_amazing")
            category = FigureCategory.criminal
            max_damage = 12
            terrain_usage = TerrainUsage.any
            cart_theft_amount = int16(100)
        }
    }

    function phrase_key() : string {
        if (mood_is(LowMoodReason.high_taxes)) {
            return "robber_tax_too_high"
        }
        if (mood_is(LowMoodReason.low_wages)) {
            return "robber_wages_too_low"
        }
        if (mood_is(LowMoodReason.no_jobs)) {
            return "robber_no_jobs"
        }
        if (mood_is(LowMoodReason.no_food)) {
            return "robber_no_food_in_city"
        }
        var keys : array<string>
        let sentiment = city().sentiment
        keys.push("robber_maybe_stealing_will_get_attention")
        keys.push("robber_i_take_what_i_want")
        keys.push("robber_more_profitable_than_other_jobs")
        keys.push("robber_take_take_take")
        keys.add_if(no_army(), "robber_city_have_no_army")
        keys.add_if(need_workers(), "robber_need_workers")
        keys.add_if(gods_are_angry(), "robber_gods_are_angry")
        keys.add_if(low_reputation(), "robber_city_is_bad")
        keys.add_if(high_unemployment(), "robber_much_unemployment")
        keys.add_if(low_entertainment(), "robber_low_entertainment")
        if (sentiment > 90) {
            keys.push("robber_city_is_amazing")
        } elif (sentiment > 50) {
            keys.push("robber_city_is_good")
        }
        return keys.pick("")
    }
}
