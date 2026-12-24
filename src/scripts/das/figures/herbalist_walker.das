module herbalist_walker

require service_walker
require figure_config

[figure(type=herbalist)]
struct HerbalistWalker : ServiceWalker {
    function config(var p : figure_herbalist_static_params) {
        with (p) {
            overlay = Overlay.apothecary
            animations.walk = Anim(pack = Pack.spr_main, id = 180, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 181, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.herbalist))
            sounds.malaria_not_a_problem = Sound(file = "apothecary_e02.wav", text = "#malaria_not_a_problem")
            sounds.malaria_outbreak_could_strike = Sound(file = "apothecary_e03.wav", text = "#malaria_outbreak_could_strike")
            sounds.herbalist_no_food_in_city = Sound(file = "herbalist_no_food_in_city.wav", text = "#herbalist_no_food_in_city")
            sounds.herbalist_city_have_no_army = Sound(file = "herbalist_city_have_no_army.wav", text = "#herbalist_city_have_no_army")
            sounds.herbalist_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.herbalist_gods_are_angry = Sound(file = "herbalist_gods_are_angry.wav", text = "#herbalist_gods_are_angry")
            sounds.herbalist_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.herbalist_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.herbalist_low_entertainment = Sound(file = "herbalist_low_entertainment.wav", text = "#herbalist_low_entertainment")
            sounds.herbalist_city_is_good = Sound(file = "herbalist_city_is_good.wav", text = "#herbalist_city_is_good")
            sounds.herbalist_city_is_amazing = Sound(file = "herbalist_city_is_amazing.wav", text = "#herbalist_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384
            permission = Permission.medicine
            malaria_risk_reduction = 25
        }
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        if (int(f.min_max_seen) > 0) {
            keys.push("malaria_outbreak_could_strike")
        } else {
            keys.push("malaria_not_a_problem")
        }
        keys.add_if(mood_is(LowMoodReason.no_food), "herbalist_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "herbalist_much_unemployment")
        keys.add_if(no_army(), "herbalist_city_have_no_army")
        keys.add_if(need_workers(), "herbalist_need_workers")
        keys.add_if(gods_are_angry(), "herbalist_gods_are_angry")
        keys.add_if(low_reputation(), "herbalist_city_is_bad")
        keys.add_if(low_entertainment(), "herbalist_low_entertainment")
        keys.add_if(sentiment > 50, "herbalist_city_is_good")
        keys.add_if(sentiment > 90, "herbalist_city_is_amazing")
        return keys.pick("malaria_not_a_problem")
    }
}
