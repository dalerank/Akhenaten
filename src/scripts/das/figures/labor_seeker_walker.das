module labor_seeker_walker

require service_walker
require figure_config

[figure(type=labor_seeker)]
struct LaborSeekerWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        with (p) {
            overlay = Overlay.damage
            animations.walk = Anim(pack = Pack.spr_main, id = 206, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 207, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.labor_seeker))
            sounds.recruiter_disease_in_city = Sound(file = "Labor_e01.wav", text = "#recruiter_disease_in_city")
            sounds.recruiter_no_food_in_city = Sound(file = "Labor_e02.wav", text = "#recruiter_no_food_in_city")
            sounds.recruiter_city_not_safety = Sound(file = "Labor_g01.wav", text = "#recruiter_city_not_safety")
            sounds.recruiter_need_workers = Sound(file = "Labor_g02.wav", text = "#recruiter_need_workers")
            sounds.recruiter_gods_are_angry = Sound(file = "Labor_g03.wav", text = "#recruiter_gods_are_angry")
            sounds.recruiter_enemies_attack = Sound(file = "Labor_g04.wav", text = "#recruiter_enemies_attack")
            sounds.recruiter_i_looking_for_the_workers = Sound(file = "Labor_g05.wav", text = "#recruiter_i_looking_for_the_workers")
            sounds.recruiter_boring = Sound(file = "Labor_g06.wav", text = "#recruiter_boring")
            sounds.recruiter_living_here = Sound(file = "Labor_g07.wav", text = "#recruiter_living_here")
            sounds.recruiter_city_is_amazing = Sound(file = "Labor_g08.wav", text = "#recruiter_city_is_amazing")
            sounds.recruiter_i_want_to_leave_city = Sound(file = "Labor_g09.wav", text = "#recruiter_i_want_to_leave_city")
            sounds.recruiter_much_unemployments = Sound(file = "Labor_g10.wav", text = "#recruiter_much_unemployments")
            sounds.recruiter_no_jobs = Sound(file = "Labor_g10.wav", text = "#recruiter_no_jobs")
            sounds.recruiter_no_some_workers = Sound(file = "Labor_g05.wav", text = "#recruiter_no_some_workers")
            sounds.recruiter_need_more_workers = Sound(file = "Labor_g02.wav", text = "#recruiter_need_more_workers")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            max_roam_length = 384
        }
    }

    function before_action() {
        if (!f.home.valid) {
            f.poof()
        }
    }

    function roaming() {
    }

    function action() {
        if (int(f.action_state) == int(RoamerAction.roaming)) {
            f.roam(TerrainUsage.roads, int(RoamerAction.returning))
        } elif (int(f.action_state) == int(RoamerAction.returning)) {
            f.return_home(TerrainUsage.roads, -1)
        }
    }

    function provide_service() : int {
        return f.count_inhabited_houses(game_feature("gameplay_change_nobles_dont_provide_labor"))
    }

    function phrase_key() : string {
        var keys : array<string>
        keys.add_if(city().workers_needed >= 0, "recruiter_no_some_workers")
        keys.add_if(need_workers(), "recruiter_need_workers")
        keys.add_if(need_many_workers(), "recruiter_need_more_workers")
        keys.add_if(city().health < 20, "recruiter_disease_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "recruiter_no_jobs")
        keys.add_if(mood_is(LowMoodReason.no_food), "recruiter_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.low_wages), "recruiter_i_want_to_leave_city")
        keys.add_if(no_army(), "recruiter_city_not_safety")
        keys.push(gods_are_angry() ? "recruiter_gods_are_angry" : "recruiter_city_is_amazing")
        keys.add_if(high_unemployment(), "recruiter_much_unemployments")
        keys.push("recruiter_i_looking_for_the_workers")
        return keys.pick("")
    }
}
