module constable_walker

require service_walker
require figure_config

[figure(type=constable)]
struct ConstableWalker : ServiceWalker {
    function config(var p : figure_constable_static_params) {
        with (p) {
            overlay = Overlay.crime
            animations.walk = Anim(pack = Pack.spr_main, id = 20, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 21, max_frames = 8, loop = false)
            animations.attack = Anim(pack = Pack.spr_main, id = 22, max_frames = 6)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.constable))
            sounds.policeman_low_crime_level = Sound(file = "police_e01.WAV", text = "#policeman_low_crime_level")
            sounds.policeman_usual_crime_level = Sound(file = "police_e02.WAV", text = "#policeman_usual_crime_level")
            sounds.policeman_very_low_crime_level = Sound(file = "police_e03.WAV", text = "#policeman_very_low_crime_level")
            sounds.policeman_iam_too_busy_that_talk = Sound(file = "police_e04.WAV", text = "#policeman_iam_too_busy_that_talk")
            sounds.policeman_i_hope_my_work_is_need = Sound(file = "police_e05.WAV", text = "#policeman_i_hope_my_work_is_need")
            sounds.policeman_city_not_safety = Sound(file = "police_e06.WAV", text = "#policeman_city_not_safety")
            sounds.policeman_need_workers = Sound(file = "police_e07.WAV", text = "#policeman_need_workers")
            sounds.policeman_enemies_are_coming = Sound(file = "police_e08.WAV", text = "#policeman_enemies_are_coming")
            sounds.policeman_desease_can_start_at_any_moment = Sound(file = "police_g01.WAV", text = "#policeman_desease_can_start_at_any_moment")
            sounds.policeman_no_food_in_city = Sound(file = "police_g02.WAV", text = "#policeman_no_food_in_city")
            sounds.policeman_no_army = Sound(file = "police_g03.WAV", text = "#policeman_no_army")
            sounds.policeman_need_more_workers = Sound(file = "police_g04.WAV", text = "#policeman_need_more_workers")
            sounds.policeman_gods_are_angry = Sound(file = "police_g05.WAV", text = "#policeman_gods_are_angry")
            sounds.policeman_no_army_2 = Sound(file = "police_g06.wav", text = "#policeman_no_army_2")
            sounds.policeman_much_unemployments = Sound(file = "police_g07.WAV", text = "#policeman_much_unemployments")
            sounds.policeman_low_entertainment = Sound(file = "police_g08.WAV", text = "#policeman_low_entertainment")
            sounds.policeman_city_is_good = Sound(file = "police_g09.WAV", text = "#policeman_city_is_good")
            sounds.policeman_city_is_amazing = Sound(file = "police_g10.WAV", text = "#policeman_city_is_amazing")
            category = FigureCategory.armed
            max_damage = 20
            attack_value = 5
            defense_value = 0
            terrain_usage = TerrainUsage.roads
            max_roam_length = 640
            home_road_radius = 2
            enemy_search_ticks = 10
            enemy_search_distance = 30
            native_distance_factor = 1
            enemy_distance_factor = 2
            animal_distance_factor = 3
            chased_animals.push(FigureType.crocodile)
            chased_animals.push(FigureType.hyena)
            chased_animals.push(FigureType.hippo)
            chased_animals.push(FigureType.lion)
            chased_animals.push(FigureType.scorpion)
            chased_animals.push(FigureType.asp)
            chased_animals.push(FigureType.mummy)
            crime_reduction = 100
            tomb_robber_arrest_distance = 22
        }
    }

    function phrase_key() : string {
        if (int(f.action_state) == int(LawWalkerAction.chase)) {
            return "policeman_enemies_are_coming"
        }
        var keys : array<string>
        let crime = int(f.min_max_seen)
        let sentiment = city().sentiment
        if (crime < 10) {
            keys.push("policeman_very_low_crime_level")
        } elif (crime < 30) {
            keys.push("policeman_low_crime_level")
        } else {
            keys.push("policeman_usual_crime_level")
        }
        keys.add_if(mood_is(LowMoodReason.no_food), "policeman_no_food_in_city")
        if (no_army()) {
            keys.push("policeman_city_not_safety")
            keys.push("policeman_enemies_are_coming")
            keys.push("policeman_no_army")
            keys.push("policeman_no_army_2")
        }
        keys.add_if(need_workers(), "policeman_need_workers")
        keys.add_if(need_many_workers(), "policeman_need_more_workers")
        keys.add_if(city().health < 20, "policeman_desease_can_start_at_any_moment")
        keys.add_if(gods_are_angry(), "policeman_gods_are_angry")
        keys.add_if(high_unemployment(), "policeman_much_unemployments")
        keys.add_if(low_entertainment(), "policeman_low_entertainment")
        if (sentiment > 90) {
            keys.push("policeman_city_is_amazing")
        } elif (sentiment > 40) {
            keys.push("policeman_city_is_good")
        }
        keys.push("policeman_iam_too_busy_that_talk")
        keys.push("policeman_i_hope_my_work_is_need")
        return keys.pick("")
    }
}
