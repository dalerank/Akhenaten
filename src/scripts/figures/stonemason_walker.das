module stonemason_walker

require service_walker
require figure_config

[figure(type=stonemason)]
struct StonemasonWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads

            animations {
                Anim walk { pack = Pack.spr_main; id = 150; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 151; max_frames = 8; loop = false }
                Anim work_ground { pack = Pack.spr_main; id = 152; max_frames = 7 }
                Anim work_wall { pack = Pack.spr_main; id = 153; max_frames = 7 }
                Anim climbing { pack = Pack.spr_main; id = 154; max_frames = 3 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.stonemason) }
            }

            sounds {
                Sound stonemason_ready { file = "stone_e01.wav"; text = "#stonemason_ready" }
                Sound stonemason_going_to_work { file = "stone_e01.wav"; text = "#stonemason_going_to_work" }
                Sound stonemason_working_ground { file = "stone_e02.wav"; text = "#stonemason_working_ground" }
                Sound stonemason_working_wall { file = "stone_e02.wav"; text = "#stonemason_working_wall" }
                Sound stonemason_work_complete { file = "stone_e02.wav"; text = "#stonemason_work_complete" }
                Sound stonemason_looking_for_work { file = "stone_e01.wav"; text = "#stonemason_looking_for_work" }
                Sound stonemason_disease_risk { file = "stonemason_disease_risk.wav"; text = "#stonemason_disease_risk" }
                Sound stonemason_no_food_in_city { file = "stonemason_no_food_in_city.wav"; text = "#stonemason_no_food_in_city" }
                Sound stonemason_city_have_no_army { file = "stonemason_city_have_no_army.wav"; text = "#stonemason_city_have_no_army" }
                Sound stonemason_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound stonemason_gods_are_angry { file = "stonemason_gods_are_angry.wav"; text = "#stonemason_gods_are_angry" }
                Sound stonemason_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound stonemason_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound stonemason_low_entertainment { file = "stonemason_low_entertainment.wav"; text = "#stonemason_low_entertainment" }
                Sound stonemason_city_is_good { file = "stonemason_city_is_good.wav"; text = "#stonemason_city_is_good" }
                Sound stonemason_city_is_amazing { file = "stonemason_city_is_amazing.wav"; text = "#stonemason_city_is_amazing" }
            }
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
