module emigrant_walker

require service_walker
require figure_config

[figure(type=emigrant)]
struct EmigrantWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 2, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 3, max_frames = 8, loop = false)
            animations.cart = Anim(pack = Pack.spr_main, id = 52, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.emigrant))
            sounds.emigrant_no_job_in_city = Sound(file = "emigrant_e01.wav", text = "#emigrant_no_job_in_city")
            sounds.emigrant_no_food_in_city = Sound(file = "emigrant_e02.wav", text = "#emigrant_no_food_in_city")
            sounds.emigrant_tax_too_high = Sound(file = "emigrant_e03.wav", text = "#emigrant_tax_too_high")
            sounds.emigrant_salary_too_low = Sound(file = "emigrant_e04.wav", text = "#emigrant_salary_too_low")
            sounds.emigrant_no_house_for_me = Sound(file = "emigrant_e05.wav", text = "#emigrant_no_house_for_me")
            sounds.emigrant_disease_risk = Sound(file = "emigrant_disease_risk.wav", text = "#emigrant_disease_risk")
            sounds.emigrant_city_have_no_army = Sound(file = "emigrant_city_have_no_army.wav", text = "#emigrant_city_have_no_army")
            sounds.emigrant_need_workers = Sound(file = "emigrant_need_workers.wav", text = "#emigrant_need_workers")
            sounds.emigrant_gods_are_angry = Sound(file = "emigrant_gods_are_angry.wav", text = "#emigrant_gods_are_angry")
            sounds.emigrant_city_is_bad = Sound(file = "emigrant_city_is_bad.wav", text = "#emigrant_city_is_bad")
            sounds.emigrant_low_entertainment = Sound(file = "emigrant_low_entertainment.wav", text = "#emigrant_low_entertainment")
            sounds.emigrant_city_is_good = Sound(file = "emigrant_city_is_good.wav", text = "#emigrant_city_is_good")
            sounds.emigrant_city_is_amazing = Sound(file = "emigrant_city_is_amazing.wav", text = "#emigrant_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.any
            can_cross_ferry = true
        }
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(mood_is(LowMoodReason.many_tents) || int(f.destination_building_id) == 0, "emigrant_no_house_for_me")
        keys.add_if(city().health < 30, "emigrant_disease_risk")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "emigrant_no_job_in_city")
        keys.add_if(mood_is(LowMoodReason.no_food), "emigrant_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.high_taxes), "emigrant_tax_too_high")
        keys.add_if(mood_is(LowMoodReason.low_wages), "emigrant_salary_too_low")
        keys.add_if(no_army(), "emigrant_city_have_no_army")
        keys.add_if(need_workers(), "emigrant_need_workers")
        keys.add_if(gods_are_angry(), "emigrant_gods_are_angry")
        keys.add_if(low_reputation(), "emigrant_city_is_bad")
        keys.add_if(low_entertainment(), "emigrant_low_entertainment")
        if (sentiment > 90) {
            keys.push("emigrant_city_is_amazing")
        } elif (sentiment > 50) {
            keys.push("emigrant_city_is_good")
        }
        return keys.pick("emigrant_no_house_for_me")
    }
}
