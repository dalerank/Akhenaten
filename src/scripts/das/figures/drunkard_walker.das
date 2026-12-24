module drunkard_walker

require service_walker
require figure_config

[figure(type=drunkard)]
struct DrunkardWalker : ServiceWalker {
    function config(var p : figure_drunkard_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 203, max_frames = 12)
            animations.back = Anim(pack = Pack.spr_main, id = 203, max_frames = 12)
            animations.womit = Anim(pack = Pack.spr_main, id = 204, max_frames = 12, duration = 4)
            animations.death = Anim(pack = Pack.spr_main, id = 205, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.drunkard))
            sounds.drunkard_need_drink = Sound(file = "drunkard_e01.wav", text = "#drunkard_need_drink")
            sounds.drunkard_going_to_tavern = Sound(file = "drunkard_e02.wav", text = "#drunkard_going_to_tavern")
            sounds.drunkard_time_for_beer = Sound(file = "drunkard_e03.wav", text = "#drunkard_time_for_beer")
            sounds.drunkard_feeling_dizzy = Sound(file = "drunkard_e04.wav", text = "#drunkard_feeling_dizzy")
            sounds.drunkard_oh_my_stomach = Sound(file = "drunkard_e05.wav", text = "#drunkard_oh_my_stomach")
            sounds.drunkard_going_home = Sound(file = "drunkard_e06.wav", text = "#drunkard_going_home")
            sounds.drunkard_disease_risk = Sound(file = "drunkard_disease_risk.wav", text = "#drunkard_disease_risk")
            sounds.drunkard_no_food_in_city = Sound(file = "drunkard_no_food_in_city.wav", text = "#drunkard_no_food_in_city")
            sounds.drunkard_city_have_no_army = Sound(file = "drunkard_city_have_no_army.wav", text = "#drunkard_city_have_no_army")
            sounds.drunkard_need_workers = Sound(file = "drunkard_need_workers.wav", text = "#drunkard_need_workers")
            sounds.drunkard_gods_are_angry = Sound(file = "drunkard_gods_are_angry.wav", text = "#drunkard_gods_are_angry")
            sounds.drunkard_city_is_bad = Sound(file = "drunkard_city_is_bad.wav", text = "#drunkard_city_is_bad")
            sounds.drunkard_much_unemployment = Sound(file = "drunkard_much_unemployment.wav", text = "#drunkard_much_unemployment")
            sounds.drunkard_low_entertainment = Sound(file = "drunkard_low_entertainment.wav", text = "#drunkard_low_entertainment")
            sounds.drunkard_city_is_good = Sound(file = "drunkard_city_is_good.wav", text = "#drunkard_city_is_good")
            sounds.drunkard_city_is_amazing = Sound(file = "drunkard_city_is_amazing.wav", text = "#drunkard_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 10
            walk_delay = uint16(50)
            womit_delay = uint16(50)
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384
        }
    }

    function city_phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(city().health < 30, "drunkard_disease_risk")
        keys.add_if(mood_is(LowMoodReason.no_food), "drunkard_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "drunkard_much_unemployment")
        keys.add_if(no_army(), "drunkard_city_have_no_army")
        keys.add_if(need_workers(), "drunkard_need_workers")
        keys.add_if(gods_are_angry(), "drunkard_gods_are_angry")
        keys.add_if(low_reputation(), "drunkard_city_is_bad")
        keys.add_if(low_entertainment(), "drunkard_low_entertainment")
        if (sentiment > 90) {
            keys.push("drunkard_city_is_amazing")
        } elif (sentiment > 50) {
            keys.push("drunkard_city_is_good")
        }
        return keys.pick("drunkard_feeling_dizzy")
    }

    function phrase_key() : string {
        let action = int(f.action_state)
        if (action == int(FigureDrunkardAction.created_sober)) {
            return "drunkard_need_drink"
        } elif (action == int(FigureDrunkardAction.enter_senet_house)) {
            return "drunkard_time_for_beer"
        } elif (action == int(FigureDrunkardAction.created)) {
            return "drunkard_feeling_dizzy"
        } elif (action == int(FigureDrunkardAction.womit)) {
            return "drunkard_oh_my_stomach"
        } elif (action == int(FigureDrunkardAction.goto_senet_house) && crt_random(2) == 0) {
            return "drunkard_going_to_tavern"
        } elif (action == int(FigureDrunkardAction.return_home) && crt_random(2) == 0) {
            return "drunkard_going_home"
        }
        return self.city_phrase_key()
    }
}
