module plagued_citizen_walker

require service_walker
require figure_config

[figure(type=plagued_citizen)]
struct PlaguedCitizenWalker : ServiceWalker {
    function config(var p : figure_plagued_citizen_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 203, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 205, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.plagued_citizen))
            sounds.plagued_i_feel_awful = Sound(file = "disease_e01.wav", text = "#plagued_i_feel_awful")
            sounds.plagued_fever_spreads = Sound(file = "plagued_fever_spreads.wav", text = "#plagued_fever_spreads")
            sounds.plagued_no_food_in_city = Sound(file = "plagued_no_food_in_city.wav", text = "#plagued_no_food_in_city")
            sounds.plagued_city_have_no_army = Sound(file = "plagued_city_have_no_army.wav", text = "#plagued_city_have_no_army")
            sounds.plagued_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.plagued_gods_are_angry = Sound(file = "plagued_gods_are_angry.wav", text = "#plagued_gods_are_angry")
            sounds.plagued_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.plagued_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.plagued_low_entertainment = Sound(file = "plagued_low_entertainment.wav", text = "#plagued_low_entertainment")
            sounds.plagued_city_is_good = Sound(file = "plagued_city_is_good.wav", text = "#plagued_city_is_good")
            sounds.plagued_city_is_amazing = Sound(file = "plagued_city_is_amazing.wav", text = "#plagued_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            spawn_wait_ticks = int16(500)
            road_radius = uint8(2)
            corpse_frames.add(0, 0)
            corpse_frames.add(2, 1)
            corpse_frames.add(4, 2)
            corpse_frames.add(6, 3)
            corpse_frames.add(8, 4)
            corpse_frames.add(32, 5)
            corpse_frames.add(72, 6)
            corpse_frames.add(152, 7)
            corpse_frames.add(256, 0)
            corpse_frames.add(258, 1)
            corpse_frames.add(260, 2)
            corpse_frames.add(262, 3)
            corpse_frames.add(264, 4)
            corpse_frames.add(288, 0)
        }
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        keys.push("plagued_i_feel_awful")
        keys.push("plagued_fever_spreads")
        keys.add_if(mood_is(LowMoodReason.no_food), "plagued_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "plagued_much_unemployment")
        keys.add_if(no_army(), "plagued_city_have_no_army")
        keys.add_if(need_workers(), "plagued_need_workers")
        keys.add_if(gods_are_angry(), "plagued_gods_are_angry")
        keys.add_if(low_reputation(), "plagued_city_is_bad")
        keys.add_if(low_entertainment(), "plagued_low_entertainment")
        keys.add_if(sentiment > 50, "plagued_city_is_good")
        keys.add_if(sentiment > 90, "plagued_city_is_amazing")
        return keys.pick("")
    }
}
