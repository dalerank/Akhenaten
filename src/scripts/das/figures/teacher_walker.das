module teacher_walker

require service_walker
require figure_config

[figure(type=teacher)]
struct TeacherWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.scribal_school
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384
            permission = Permission.education

            animations {
                Anim walk { pack = Pack.spr_main; id = 201; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 202; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = 29 }
            }

            sounds {
                Sound teacher_festival_info { file = "teacher_e01.wav"; text = "#teacher_festival_info" }
                Sound teacher_low_entertainment { file = "teacher_e01.wav"; text = "#teacher_low_entertainment" }
                Sound teacher_desease_can_start_at_any_moment { file = "teacher_g01.wav"; text = "#teacher_desease_can_start_at_any_moment" }
                Sound teacher_no_food_in_city { file = "teacher_g02.wav"; text = "#teacher_no_food_in_city" }
                Sound teacher_city_not_safety { file = "teacher_g03.wav"; text = "#teacher_city_not_safety" }
                Sound teacher_need_workers { file = "teacher_g04.wav"; text = "#teacher_need_workers" }
                Sound teacher_gods_are_angry { file = "teacher_g05.wav"; text = "#teacher_gods_are_angry" }
                Sound teacher_low_rating { file = "teacher_g06.wav"; text = "#teacher_low_rating" }
                Sound teacher_much_unemployments { file = "teacher_g07.wav"; text = "#teacher_much_unemployments" }
                Sound teacher_city_is_good { file = "teacher_g08.wav"; text = "#teacher_city_is_good" }
                Sound teacher_city_much_better { file = "teacher_g09.wav"; text = "#teacher_city_much_better" }
                Sound teacher_city_is_amazing { file = "teacher_g10.wav"; text = "#teacher_city_is_amazing" }
            }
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
