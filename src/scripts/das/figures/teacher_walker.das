module teacher_walker

require service_walker
require figure_config

[figure(type=teacher)]
struct TeacherWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        with (p) {
            overlay = Overlay.scribal_school
            animations.walk = Anim(pack = Pack.spr_main, id = 201, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 202, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = 29)
            sounds.teacher_festival_info = Sound(file = "teacher_e01.wav", text = "#teacher_festival_info")
            sounds.teacher_low_entertainment = Sound(file = "teacher_e01.wav", text = "#teacher_low_entertainment")
            sounds.teacher_desease_can_start_at_any_moment = Sound(file = "teacher_g01.wav", text = "#teacher_desease_can_start_at_any_moment")
            sounds.teacher_no_food_in_city = Sound(file = "teacher_g02.wav", text = "#teacher_no_food_in_city")
            sounds.teacher_city_not_safety = Sound(file = "teacher_g03.wav", text = "#teacher_city_not_safety")
            sounds.teacher_need_workers = Sound(file = "teacher_g04.wav", text = "#teacher_need_workers")
            sounds.teacher_gods_are_angry = Sound(file = "teacher_g05.wav", text = "#teacher_gods_are_angry")
            sounds.teacher_low_rating = Sound(file = "teacher_g06.wav", text = "#teacher_low_rating")
            sounds.teacher_much_unemployments = Sound(file = "teacher_g07.wav", text = "#teacher_much_unemployments")
            sounds.teacher_city_is_good = Sound(file = "teacher_g08.wav", text = "#teacher_city_is_good")
            sounds.teacher_city_much_better = Sound(file = "teacher_g09.wav", text = "#teacher_city_much_better")
            sounds.teacher_city_is_amazing = Sound(file = "teacher_g10.wav", text = "#teacher_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384
            permission = Permission.education
        }
    }

    function provide_service() : int {
        return f.cover_inhabited_houses(HouseCoverage.school)
    }

    function phrase_key() : string {
        var keys : array<string>
        let sentiment = city().sentiment
        keys.add_if(city().health < 20, "teacher_desease_can_start_at_any_moment")
        keys.add_if(low_entertainment(), "teacher_low_entertainment")
        keys.add_if(mood_is(LowMoodReason.no_food), "teacher_no_food_in_city")
        keys.add_if(no_army(), "teacher_city_not_safety")
        keys.add_if(gods_are_angry(), "teacher_gods_are_angry")
        keys.add_if(need_workers(), "teacher_need_workers")
        keys.add_if(low_reputation(), "teacher_low_rating")
        keys.add_if(city().unemployment_percentage >= 15, "teacher_much_unemployments")
        if (sentiment > 90) {
            keys.push("teacher_city_is_amazing")
        } elif (sentiment > 70) {
            keys.push("teacher_city_much_better")
        } elif (sentiment > 40) {
            keys.push("teacher_city_is_good")
        }
        keys.push("teacher_festival_info")
        return keys.pick("")
    }
}
