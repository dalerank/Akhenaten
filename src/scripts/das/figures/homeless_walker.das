module homeless_walker

require service_walker
require figure_config

[figure(type=homeless)]
struct HomelessWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 12, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 13, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.homeless))
            sounds.homeless_no_job_in_city = Sound(file = "emigrant_e01.wav", text = "#homeless_no_job_in_city")
            sounds.homeless_no_food_in_city = Sound(file = "emigrant_e02.wav", text = "#homeless_no_food_in_city")
            sounds.homeless_tax_too_high = Sound(file = "emigrant_e03.wav", text = "#homeless_tax_too_high")
            sounds.homeless_salary_too_low = Sound(file = "emigrant_e04.wav", text = "#homeless_salary_too_low")
            sounds.homeless_found_new_house = Sound(file = "immigrant_e02.wav", text = "#homeless_found_new_house")
            sounds.homeless_no_house_for_me = Sound(file = "emigrant_e05.wav", text = "#homeless_no_house_for_me")
            sounds.homeless_need_workers = Sound(file = "emigrant_need_workers.wav", text = "#homeless_need_workers")
            sounds.homeless_city_is_bad = Sound(file = "emigrant_city_is_bad.wav", text = "#homeless_city_is_bad")
            sounds.homeless_gods_are_angry = Sound(file = "emigrant_gods_are_angry.wav", text = "#homeless_gods_are_angry")
            sounds.homeless_i_cant_find_a_place_to_live = Sound(file = "vagrant_e02.wav", text = "#homeless_i_cant_find_a_place_to_live")
            sounds.homeless_city_bad_reputation = Sound(file = "vagrant_e02.wav", text = "#homeless_city_bad_reputation")
            sounds.homeless_city_is_good = Sound(file = "emigrant_city_is_good.wav", text = "#homeless_city_is_good")
            sounds.homeless_i_was_kicked_out_of_my_home = Sound(file = "vagrant_e01.wav", text = "#homeless_i_was_kicked_out_of_my_home")
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.prefer_roads
            can_cross_ferry = true
        }
    }

    function phrase_key() : string {
        if (mood_is(LowMoodReason.no_jobs)) {
            return "homeless_no_job_in_city"
        }
        if (mood_is(LowMoodReason.no_food)) {
            return "homeless_no_food_in_city"
        }
        if (mood_is(LowMoodReason.high_taxes)) {
            return "homeless_tax_too_high"
        }
        if (mood_is(LowMoodReason.low_wages)) {
            return "homeless_salary_too_low"
        }
        var keys : array<string>
        let action = int(f.action_state)
        let sentiment = city().sentiment
        keys.add_if(action == int(HomelessAction.action_1_homeless_going_to_house) || action == int(HomelessAction.legacy_homeless_going_to_house), "homeless_found_new_house")
        keys.add_if(action == int(HomelessAction.action_3_homeless_leaving) || action == int(HomelessAction.legacy_homeless_leaving), "homeless_no_house_for_me")
        keys.add_if(need_workers(), "homeless_need_workers")
        keys.add_if(low_reputation(), "homeless_city_is_bad")
        keys.add_if(gods_are_angry(), "homeless_gods_are_angry")
        if (sentiment < 30) {
            keys.push("homeless_city_bad_reputation")
        } elif (sentiment > 50) {
            keys.push("homeless_city_is_good")
        }
        keys.push("homeless_i_was_kicked_out_of_my_home")
        keys.push("homeless_i_cant_find_a_place_to_live")
        return keys.pick("")
    }
}
