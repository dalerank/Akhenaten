module fireman_walker

require service_walker
require figure_config

[figure(type=fireman)]
struct FiremanWalker : ServiceWalker {
    function config(var p : figure_fireman_static_params) {
        with (p) {
            overlay = Overlay.fire
            animations.walk = Anim(pack = Pack.spr_main, id = 6, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 7, max_frames = 8, loop = false)
            animations.fight_fire = Anim(pack = Pack.spr_main, id = 8, max_frames = 36)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.fireman))
            sounds.fireman_fighting_fire = Sound(file = "fireman_e01.wav", text = "#fireman_fighting_fire")
            sounds.fireman_going_to_fire = Sound(file = "fireman_e02.wav", text = "#fireman_going_to_fire")
            sounds.fireman_fighting_fire_also = Sound(file = "fireman_e03.wav", text = "#fireman_fighting_fire_also")
            sounds.fireman_desease_can_start_at_any_moment = Sound(file = "fireman_g01.wav", text = "#fireman_desease_can_start_at_any_moment")
            sounds.fireman_no_food_in_city = Sound(file = "fireman_g02.wav", text = "#fireman_no_food_in_city")
            sounds.fireman_city_not_safety_workers_leaving = Sound(file = "fireman_g03.wav", text = "#fireman_city_not_safety_workers_leaving")
            sounds.fireman_need_workers = Sound(file = "fireman_g04.wav", text = "#fireman_need_workers")
            sounds.fireman_gods_are_angry = Sound(file = "fireman_g05.wav", text = "#fireman_gods_are_angry")
            sounds.fireman_hight_fire_level = Sound(file = "fireman_g06.wav", text = "#fireman_hight_fire_level")
            sounds.fireman_need_more_workers = Sound(file = "fireman_g07.wav", text = "#fireman_need_more_workers")
            sounds.fireman_low_entertainment = Sound(file = "fireman_g08.wav", text = "#fireman_low_entertainment")
            sounds.fireman_gods_are_pleasures = Sound(file = "fireman_g09.wav", text = "#fireman_gods_are_pleasures")
            sounds.fireman_city_is_amazing = Sound(file = "fireman_g10.wav", text = "#fireman_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.animal
            max_roam_length = 640
            permission = Permission.maintenance
            fire_detection_distance = 25
            risk_reduction_strength = 100
            risk_reduction_amount = 100
            record_path = true
        }
    }

    function phrase_key() : string {
        var keys : array<string>
        let action = int(f.action_state)
        if (action == int(FiremanAction.going_to_fire)) {
            return "fireman_going_to_fire"
        } elif (action == int(FiremanAction.at_fire)) {
            keys.push("fireman_fighting_fire")
            keys.push("fireman_fighting_fire_also")
            return keys.pick("")
        }
        keys.add_if(city().health < 20, "fireman_desease_can_start_at_any_moment")
        keys.add_if(mood_is(LowMoodReason.no_food), "fireman_no_food_in_city")
        keys.add_if(no_army(), "fireman_city_not_safety_workers_leaving")
        keys.add_if(need_workers(), "fireman_need_workers")
        keys.add_if(need_many_workers(), "fireman_need_more_workers")
        keys.add_if(city().high_fire_risk, "fireman_hight_fire_level")
        keys.push(gods_are_angry() ? "fireman_gods_are_angry" : "fireman_gods_are_pleasures")
        keys.add_if(low_entertainment(), "fireman_low_entertainment")
        keys.add_if(city().sentiment > 90, "fireman_city_is_amazing")
        return keys.pick("")
    }
}
