module stonemason_walker

require service_walker
require figure_config

[figure(type=stonemason)]
struct StonemasonWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 150, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 151, max_frames = 8, loop = false)
            animations.work_ground = Anim(pack = Pack.spr_main, id = 152, max_frames = 7)
            animations.work_wall = Anim(pack = Pack.spr_main, id = 153, max_frames = 7)
            animations.climbing = Anim(pack = Pack.spr_main, id = 154, max_frames = 3)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.stonemason))
            sounds.stonemason_ready = Sound(file = "stone_e01.wav", text = "#stonemason_ready")
            sounds.stonemason_going_to_work = Sound(file = "stone_e01.wav", text = "#stonemason_going_to_work")
            sounds.stonemason_working_ground = Sound(file = "stone_e02.wav", text = "#stonemason_working_ground")
            sounds.stonemason_working_wall = Sound(file = "stone_e02.wav", text = "#stonemason_working_wall")
            sounds.stonemason_work_complete = Sound(file = "stone_e02.wav", text = "#stonemason_work_complete")
            sounds.stonemason_looking_for_work = Sound(file = "stone_e01.wav", text = "#stonemason_looking_for_work")
            sounds.stonemason_disease_risk = Sound(file = "stonemason_disease_risk.wav", text = "#stonemason_disease_risk")
            sounds.stonemason_no_food_in_city = Sound(file = "stonemason_no_food_in_city.wav", text = "#stonemason_no_food_in_city")
            sounds.stonemason_city_have_no_army = Sound(file = "stonemason_city_have_no_army.wav", text = "#stonemason_city_have_no_army")
            sounds.stonemason_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.stonemason_gods_are_angry = Sound(file = "stonemason_gods_are_angry.wav", text = "#stonemason_gods_are_angry")
            sounds.stonemason_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.stonemason_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.stonemason_low_entertainment = Sound(file = "stonemason_low_entertainment.wav", text = "#stonemason_low_entertainment")
            sounds.stonemason_city_is_good = Sound(file = "stonemason_city_is_good.wav", text = "#stonemason_city_is_good")
            sounds.stonemason_city_is_amazing = Sound(file = "stonemason_city_is_amazing.wav", text = "#stonemason_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
        }
    }

    function action_phrase() : string {
        let action = int(f.action_state)
        if (action == int(StonemasonAction.created) || action == int(StonemasonAction.created_roaming)) {
            return "stonemason_ready"
        } elif (action == int(StonemasonAction.going) || action == int(StonemasonAction.going_to_statue)) {
            return "stonemason_going_to_work"
        } elif (action == int(StonemasonAction.work_ground)
                || action == int(StonemasonAction.work_statue_ground)) {
            return "stonemason_working_ground"
        } elif (action == int(StonemasonAction.work_wall) || action == int(StonemasonAction.work_obelisk)
                || action == int(StonemasonAction.work_statue_wall)) {
            return "stonemason_working_wall"
        } elif (action == int(StonemasonAction.return_home)) {
            return "stonemason_work_complete"
        } elif (action == int(StonemasonAction.going_to_place) || action == int(StonemasonAction.waiting_resources)
                || action == int(StonemasonAction.looking_for_work_tile) || action == int(StonemasonAction.random_tile)) {
            return "stonemason_looking_for_work"
        }
        return ""
    }

    function phrase_key() : string {
        let key = self.action_phrase()
        return empty(key) ? city_phrase("stonemason", "stonemason_ready") : key
    }
}
