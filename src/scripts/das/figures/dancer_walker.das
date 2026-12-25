module dancer_walker

require entertainer
require figure_config

[figure(type=dancer)]
struct DancerWalker : Entertainer {
    function config(var p : figure_static_params) {
        with (p) {
            overlay = Overlay.pavilion
            animations.walk = Anim(pack = Pack.spr_main, id = 128, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 129, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.dancer))
            sounds.dancer_i_like_festivals = Sound(file = "dancer_e01.wav", text = "#dancer_i_like_festivals")
            sounds.dancer_desease_can_start_at_any_moment = Sound(file = "dancer_g01.wav", text = "#dancer_desease_can_start_at_any_moment")
            sounds.dancer_no_food_in_city = Sound(file = "dancer_g02.wav", text = "#dancer_no_food_in_city")
            sounds.dancer_city_not_safety_workers_leaving = Sound(file = "dancer_g03.wav", text = "#dancer_city_not_safety_workers_leaving")
            sounds.dancer_need_workers = Sound(file = "dancer_g04.wav", text = "#dancer_need_workers")
            sounds.dancer_gods_are_angry = Sound(file = "dancer_g05.wav", text = "#dancer_gods_are_angry")
            sounds.dancer_city_is_bad = Sound(file = "dancer_g06.wav", text = "#dancer_city_is_bad")
            sounds.dancer_much_unemployments = Sound(file = "dancer_g07.wav", text = "#dancer_much_unemployments")
            sounds.dancer_salary_too_low = Sound(file = "dancer_g08.wav", text = "#dancer_salary_too_low")
            sounds.dancer_city_is_good = Sound(file = "dancer_g09.wav", text = "#dancer_city_is_good")
            sounds.dancer_city_is_amazing = Sound(file = "dancer_g10.wav", text = "#dancer_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.roads
            max_roam_length = 512
            permission = Permission.entertainer
        }
    }

    function venues() : BuildingType[3] {
        return fixed_array(BuildingType.pavillion, BuildingType.none, BuildingType.none)
    }

    function add_show(var show : EntertainmentData) {
        show.dancer_visited = uint8(entertainer_settings.show_days)
    }

    function provide_service() : int {
        return f.cover_inhabited_houses(HouseCoverage.pavilion_dancer)
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(festival_was_near(), "dancer_i_like_festivals")
        keys.add_if(city().health < 20, "dancer_desease_can_start_at_any_moment")
        keys.add_if(mood_is(LowMoodReason.no_food), "dancer_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.low_wages), "dancer_salary_too_low")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "dancer_much_unemployments")
        keys.add_if(no_army(), "dancer_city_not_safety_workers_leaving")
        keys.add_if(need_workers(), "dancer_need_workers")
        keys.add_if(gods_are_angry(), "dancer_gods_are_angry")
        keys.add_if(low_reputation(), "dancer_city_is_bad")
        keys.add_if(sentiment > 50, "dancer_city_is_good")
        keys.add_if(sentiment > 90, "dancer_city_is_amazing")
        return keys.pick("dancer_city_is_good")
    }
}
