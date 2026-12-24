module protestor_walker

require service_walker
require figure_config

[figure(type=protester)]
struct ProtestorWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        with (p) {
            overlay = Overlay.crime
            animations.walk = Anim(pack = Pack.spr_main, id = 32, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 33, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.protester))
            sounds.protestor_we_want_justice = Sound(file = "protestor_we_want_justice.wav", text = "#protestor_we_want_justice")
            sounds.protestor_tax_too_high = Sound(file = "protestor_tax_too_high.wav", text = "#protestor_tax_too_high")
            sounds.protestor_wages_too_low = Sound(file = "protestor_wages_too_low.wav", text = "#protestor_wages_too_low")
            sounds.protestor_no_jobs = Sound(file = "protestor_no_jobs.wav", text = "#protestor_no_jobs")
            sounds.protestor_no_food_in_city = Sound(file = "protestor_no_food_in_city.wav", text = "#protestor_no_food_in_city")
            sounds.protestor_city_have_no_army = Sound(file = "protestor_city_have_no_army.wav", text = "#protestor_city_have_no_army")
            sounds.protestor_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.protestor_gods_are_angry = Sound(file = "protestor_gods_are_angry.wav", text = "#protestor_gods_are_angry")
            sounds.protestor_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.protestor_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.protestor_low_entertainment = Sound(file = "protestor_low_entertainment.wav", text = "#protestor_low_entertainment")
            sounds.protestor_city_is_good = Sound(file = "protestor_city_is_good.wav", text = "#protestor_city_is_good")
            sounds.protestor_city_is_amazing = Sound(file = "protestor_city_is_amazing.wav", text = "#protestor_city_is_amazing")
            category = FigureCategory.criminal
            max_damage = 12
            terrain_usage = TerrainUsage.any
        }
    }

    function phrase_key() : string {
        if (mood_is(LowMoodReason.high_taxes)) {
            return "protestor_tax_too_high"
        }
        if (mood_is(LowMoodReason.low_wages)) {
            return "protestor_wages_too_low"
        }
        if (mood_is(LowMoodReason.no_jobs)) {
            return "protestor_no_jobs"
        }
        if (mood_is(LowMoodReason.no_food)) {
            return "protestor_no_food_in_city"
        }
        var keys : array<string>
        let sentiment = city().sentiment
        keys.push("protestor_we_want_justice")
        keys.add_if(no_army(), "protestor_city_have_no_army")
        keys.add_if(need_workers(), "protestor_need_workers")
        keys.add_if(gods_are_angry(), "protestor_gods_are_angry")
        keys.add_if(low_reputation(), "protestor_city_is_bad")
        keys.add_if(high_unemployment(), "protestor_much_unemployment")
        keys.add_if(low_entertainment(), "protestor_low_entertainment")
        if (sentiment > 90) {
            keys.push("protestor_city_is_amazing")
        } elif (sentiment > 50) {
            keys.push("protestor_city_is_good")
        }
        return keys.pick("")
    }
}
