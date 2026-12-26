module scriber_walker

require service_walker
require figure_config

[figure(type=scriber)]
struct ScriberWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        with (p) {
            overlay = Overlay.scribal_school
            animations.walk = Anim(pack = Pack.spr_main, id = 199, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 200, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 29)
            sounds.scriber_these_festivals = Sound(file = "scribe_e01.wav", text = "#scriber_these_festivals")
            sounds.scriber_plague_could_break_out = Sound(file = "scribe_g01.wav", text = "#scriber_plague_could_break_out")
            sounds.scriber_no_food_in_city = Sound(file = "scribe_g02.wav", text = "#scriber_no_food_in_city")
            sounds.scriber_defenses_are_weak = Sound(file = "scribe_g03.wav", text = "#scriber_defenses_are_weak")
            sounds.scriber_need_more_workers = Sound(file = "scribe_g04.wav", text = "#scriber_need_more_workers")
            sounds.scriber_gods_are_angry = Sound(file = "scribe_g05.wav", text = "#scriber_gods_are_angry")
            sounds.scriber_reputation_is_low = Sound(file = "scribe_g06.wav", text = "#scriber_reputation_is_low")
            sounds.scriber_high_unemployment = Sound(file = "scribe_g07.wav", text = "#scriber_high_unemployment")
            sounds.scriber_low_entertainment = Sound(file = "scribe_g08.wav", text = "#scriber_low_entertainment")
            sounds.scriber_city_is_ok = Sound(file = "scribe_g09.wav", text = "#scriber_city_is_ok")
            sounds.scriber_city_is_amazing = Sound(file = "scribe_g10.wav", text = "#scriber_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384
        }
    }

    function provide_service() : int {
        return f.cover_all_houses(HouseCoverage.academy)
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        if (low_entertainment()) {
            keys.push("scriber_these_festivals")
            keys.push("scriber_low_entertainment")
        }
        keys.add_if(city().health < 40, "scriber_plague_could_break_out")
        keys.add_if(mood_is(LowMoodReason.no_food), "scriber_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "scriber_high_unemployment")
        keys.add_if(no_army(), "scriber_defenses_are_weak")
        keys.add_if(need_workers(), "scriber_need_more_workers")
        keys.add_if(gods_are_angry(), "scriber_gods_are_angry")
        keys.add_if(low_reputation(), "scriber_reputation_is_low")
        if (sentiment > 90) {
            keys.push("scriber_city_is_amazing")
        } elif (sentiment > 50) {
            keys.push("scriber_city_is_ok")
        }
        return keys.pick("scriber_city_is_ok")
    }
}
