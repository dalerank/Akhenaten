module immigrant_walker

require service_walker
require figure_config

[figure(type=immigrant)]
struct ImmigrantWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 14, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 15, max_frames = 8, loop = false)
            animations.swim = Anim(pack = Pack.spr_main, id = 138, max_frames = 4, duration = 4)
            animations.cart = Anim(pack = Pack.spr_main, id = 52, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.immigrant))
            sounds.immigrant_im_new_here = Sound(file = "immigrant_e01.wav", text = "#immigrant_im_new_here")
            sounds.immigrant_heard_there_is_a_job_here = Sound(file = "immigrant_e02.wav", text = "#immigrant_heard_there_is_a_job_here")
            sounds.immigrant_city_has_plenty_of_food = Sound(file = "immigrant_e03.wav", text = "#immigrant_city_has_plenty_of_food")
            sounds.immigrant_disease_risk = Sound(file = "immigrant_disease_risk.wav", text = "#immigrant_disease_risk")
            sounds.immigrant_city_have_no_army = Sound(file = "immigrant_city_have_no_army.wav", text = "#immigrant_city_have_no_army")
            sounds.immigrant_need_workers = Sound(file = "immigrant_need_workers.wav", text = "#immigrant_need_workers")
            sounds.immigrant_gods_are_angry = Sound(file = "immigrant_gods_are_angry.wav", text = "#immigrant_gods_are_angry")
            sounds.immigrant_city_is_bad = Sound(file = "immigrant_city_is_bad.wav", text = "#immigrant_city_is_bad")
            sounds.immigrant_much_unemployment = Sound(file = "immigrant_much_unemployment.wav", text = "#immigrant_much_unemployment")
            sounds.immigrant_low_entertainment = Sound(file = "immigrant_low_entertainment.wav", text = "#immigrant_low_entertainment")
            sounds.immigrant_city_is_good = Sound(file = "immigrant_city_is_good.wav", text = "#immigrant_city_is_good")
            sounds.immigrant_city_is_amazing = Sound(file = "immigrant_city_is_amazing.wav", text = "#immigrant_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.any
            can_cross_ferry = true
        }
    }

    function phrase_key() : string {
        var keys : array<string>
        let action = int(f.action_state)
        let sentiment = city().sentiment
        if (action == int(ImmigrantAction.created) || action == int(CommonAction.recalculate)) {
            keys.push("immigrant_im_new_here")
        } elif (action == int(ImmigrantAction.arriving)) {
            keys.push("immigrant_heard_there_is_a_job_here")
        } elif (action == int(ImmigrantAction.entering_house)) {
            keys.push("immigrant_city_has_plenty_of_food")
        }
        keys.add_if(city().health < 30, "immigrant_disease_risk")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "immigrant_much_unemployment")
        keys.add_if(no_army(), "immigrant_city_have_no_army")
        keys.add_if(need_workers(), "immigrant_need_workers")
        keys.add_if(gods_are_angry(), "immigrant_gods_are_angry")
        keys.add_if(low_reputation(), "immigrant_city_is_bad")
        keys.add_if(low_entertainment(), "immigrant_low_entertainment")
        keys.add_if(sentiment > 50, "immigrant_city_is_good")
        keys.add_if(sentiment > 90, "immigrant_city_is_amazing")
        keys.add_if(empty(keys), "immigrant_im_new_here")
        return keys.pick("")
    }
}
