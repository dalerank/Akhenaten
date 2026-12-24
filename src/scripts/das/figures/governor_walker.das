module governor_walker

require service_walker
require figure_config

[figure(type=governor)]
struct GovernorWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 189, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 190, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.governor))
            sounds.governor_city_left_much_nobles = Sound(file = "governor_e01.wav", text = "#governor_city_left_much_nobles")
            sounds.governor_festival_was_near = Sound(file = "governor_e02.wav", text = "#governor_festival_was_near")
            sounds.governor_disease_risk = Sound(file = "governor_disease_risk.wav", text = "#governor_disease_risk")
            sounds.governor_no_food_in_city = Sound(file = "governor_no_food_in_city.wav", text = "#governor_no_food_in_city")
            sounds.governor_city_have_no_army = Sound(file = "governor_city_have_no_army.wav", text = "#governor_city_have_no_army")
            sounds.governor_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.governor_gods_are_angry = Sound(file = "governor_gods_are_angry.wav", text = "#governor_gods_are_angry")
            sounds.governor_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.governor_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.governor_low_entertainment = Sound(file = "governor_low_entertainment.wav", text = "#governor_low_entertainment")
            sounds.governor_city_is_good = Sound(file = "governor_city_is_good.wav", text = "#governor_city_is_good")
            sounds.governor_city_is_amazing = Sound(file = "governor_city_is_amazing.wav", text = "#governor_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
        }
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        let nobles = city().people_in_manors
        keys.add_if(nobles > 0 && 100 * city().nobles_left_this_year / nobles > 10, "governor_city_left_much_nobles")
        keys.add_if(city().months_since_festival < 6, "governor_festival_was_near")
        keys.add_if(city().health < 30, "governor_disease_risk")
        keys.add_if(mood_is(LowMoodReason.no_food), "governor_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "governor_much_unemployment")
        keys.add_if(no_army(), "governor_city_have_no_army")
        keys.add_if(need_workers(), "governor_need_workers")
        keys.add_if(gods_are_angry(), "governor_gods_are_angry")
        keys.add_if(low_reputation(), "governor_city_is_bad")
        keys.add_if(low_entertainment(), "governor_low_entertainment")
        keys.add_if(sentiment > 50, "governor_city_is_good")
        keys.add_if(sentiment > 90, "governor_city_is_amazing")
        keys.add_if(empty(keys), "governor_festival_was_near")
        return keys.pick("")
    }
}
