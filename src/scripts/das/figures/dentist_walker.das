module dentist_walker

require service_walker
require figure_config

[figure(type=dentist)]
struct DentistWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 182, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 183, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.dentist))
            sounds.dentist_concerned_about_plague = Sound(file = "dentist_g01.wav", text = "#dentist_concerned_about_plague")
            sounds.dentist_no_food_in_city = Sound(file = "dentist_g02.wav", text = "#dentist_no_food_in_city")
            sounds.dentist_defenses_weak = Sound(file = "dentist_g03.wav", text = "#dentist_defenses_are_weak")
            sounds.dentist_need_more_workers = Sound(file = "dentist_g04.wav", text = "#dentist_need_more_workers")
            sounds.dentist_gods_are_angry = Sound(file = "dentist_g05.wav", text = "#dentist_gods_are_angry")
            sounds.dentist_reputation_is_low = Sound(file = "dentist_g06.wav", text = "#dentist_reputation_is_low")
            sounds.dentist_unemployment_is_high = Sound(file = "dentist_g07.wav", text = "#dentist_much_unemployments")
            sounds.dentist_low_entertainment = Sound(file = "dentist_g08.wav", text = "#dentist_low_entertainment")
            sounds.dentist_city_is_ok = Sound(file = "dentist_g09.wav", text = "#dentist_city_is_ok")
            sounds.dentist_city_is_the_best = Sound(file = "dentist_g10.wav", text = "#dentist_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384
            permission = Permission.medicine
        }
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(city().health < 40, "dentist_concerned_about_plague")
        keys.add_if(mood_is(LowMoodReason.no_food), "dentist_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "dentist_unemployment_is_high")
        keys.add_if(no_army(), "dentist_defenses_weak")
        keys.add_if(need_workers(), "dentist_need_more_workers")
        keys.add_if(gods_are_angry(), "dentist_gods_are_angry")
        keys.add_if(low_reputation(), "dentist_reputation_is_low")
        keys.add_if(low_entertainment(), "dentist_low_entertainment")
        if (sentiment > 90) {
            keys.push("dentist_city_is_the_best")
        } elif (sentiment > 50) {
            keys.push("dentist_city_is_ok")
        }
        return keys.pick("dentist_city_is_ok")
    }
}
