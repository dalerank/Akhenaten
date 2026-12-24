module rioter_walker

require service_walker
require figure_config

[figure(type=rioter)]
struct RioterWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        with (p) {
            overlay = Overlay.crime
            animations.walk = Anim(pack = Pack.spr_main, id = 29, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 30, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.spr_main, id = 31, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.rioter))
            sounds.rioter_burn_it_down = Sound(file = "rioter_burn_it_down.wav", text = "#rioter_burn_it_down")
            sounds.rioter_tax_too_high = Sound(file = "rioter_tax_too_high.wav", text = "#rioter_tax_too_high")
            sounds.rioter_wages_too_low = Sound(file = "rioter_wages_too_low.wav", text = "#rioter_wages_too_low")
            sounds.rioter_no_jobs = Sound(file = "rioter_no_jobs.wav", text = "#rioter_no_jobs")
            sounds.rioter_no_food_in_city = Sound(file = "rioter_no_food_in_city.wav", text = "#rioter_no_food_in_city")
            sounds.rioter_city_have_no_army = Sound(file = "rioter_city_have_no_army.wav", text = "#rioter_city_have_no_army")
            sounds.rioter_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.rioter_gods_are_angry = Sound(file = "rioter_gods_are_angry.wav", text = "#rioter_gods_are_angry")
            sounds.rioter_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.rioter_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.rioter_low_entertainment = Sound(file = "rioter_low_entertainment.wav", text = "#rioter_low_entertainment")
            sounds.rioter_city_is_good = Sound(file = "rioter_city_is_good.wav", text = "#rioter_city_is_good")
            sounds.rioter_city_is_amazing = Sound(file = "rioter_city_is_amazing.wav", text = "#rioter_city_is_amazing")
            category = FigureCategory.criminal
            max_damage = 12
            terrain_usage = TerrainUsage.any
        }
    }

    function phrase_key() : string {
        if (mood_is(LowMoodReason.high_taxes)) {
            return "rioter_tax_too_high"
        }
        if (mood_is(LowMoodReason.low_wages)) {
            return "rioter_wages_too_low"
        }
        if (mood_is(LowMoodReason.no_jobs)) {
            return "rioter_no_jobs"
        }
        if (mood_is(LowMoodReason.no_food)) {
            return "rioter_no_food_in_city"
        }
        var keys : array<string>
        let sentiment = city().sentiment
        keys.push("rioter_burn_it_down")
        keys.add_if(no_army(), "rioter_city_have_no_army")
        keys.add_if(need_workers(), "rioter_need_workers")
        keys.add_if(gods_are_angry(), "rioter_gods_are_angry")
        keys.add_if(low_reputation(), "rioter_city_is_bad")
        keys.add_if(high_unemployment(), "rioter_much_unemployment")
        keys.add_if(low_entertainment(), "rioter_low_entertainment")
        if (sentiment > 90) {
            keys.push("rioter_city_is_amazing")
        } elif (sentiment > 50) {
            keys.push("rioter_city_is_good")
        }
        return keys.pick("")
    }
}
