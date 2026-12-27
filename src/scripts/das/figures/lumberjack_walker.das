module lumberjack_walker

require service_walker
require figure_config

[figure(type=lumberjack)]
struct LumberjackWalker : ServiceWalker {
    function config(var p : figure_lumberjack_static_params) {
        p {
            category = FigureCategory.armed
            max_damage = 40
            attack_value = 4
            terrain_usage = TerrainUsage.any
            can_cross_ferry = true
            boards_ferry = true
            max_amount = 25

            animations {
                Anim walk { pack = Pack.spr_main; id = 73; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 74; max_frames = 8; loop = false }
                Anim work { pack = Pack.spr_main; id = 75; max_frames = 12 }
                Anim back { pack = Pack.spr_main; id = 76; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.lumberjack) }
            }

            sounds {
                Sound lumberjack_hunting { file = "woodcutter_e01.wav"; text = "#lumberjack_hunting" }
                Sound lumberjack_back { file = "woodcutter_e02.wav"; text = "#lumberjack_back" }
                Sound lumberjack_disease_risk { file = "lumberjack_disease_risk.wav"; text = "#lumberjack_disease_risk" }
                Sound lumberjack_no_food_in_city { file = "lumberjack_no_food_in_city.wav"; text = "#lumberjack_no_food_in_city" }
                Sound lumberjack_city_have_no_army { file = "lumberjack_city_have_no_army.wav"; text = "#lumberjack_city_have_no_army" }
                Sound lumberjack_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound lumberjack_gods_are_angry { file = "lumberjack_gods_are_angry.wav"; text = "#lumberjack_gods_are_angry" }
                Sound lumberjack_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound lumberjack_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound lumberjack_low_entertainment { file = "lumberjack_low_entertainment.wav"; text = "#lumberjack_low_entertainment" }
                Sound lumberjack_city_is_good { file = "lumberjack_city_is_good.wav"; text = "#lumberjack_city_is_good" }
                Sound lumberjack_city_is_amazing { file = "lumberjack_city_is_amazing.wav"; text = "#lumberjack_city_is_amazing" }
            }
        }
    }

    function action_phrase() : string {
        let action = int(f.action_state)
        if (action == int(LumberjackAction.created) || action == int(LumberjackAction.recalculate)
                || action == int(LumberjackAction.goto_resource) || action == int(LumberjackAction.work)) {
            return "lumberjack_hunting"
        } elif (action == int(LumberjackAction.return_home)) {
            return "lumberjack_back"
        }
        return ""
    }

    function phrase_key() : string {
        var keys : array<string>
        let key = self.action_phrase()
        keys.add_if(!empty(key), key)
        keys.add_city_phrases("lumberjack")
        keys.add_if(empty(keys), "lumberjack_hunting")
        return keys.pick("")
    }
}
