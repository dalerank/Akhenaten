module lumberjack_walker

require gatherer
require figure_config

struct Config {
    lost_wait_ticks : int = 10
}

let settings = Config()

function advance_action(var f : Figure; action : LumberjackAction) {
    f.advance_action(int(action))
}

[figure(type=lumberjack)]
struct LumberjackWalker : Gatherer {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.armed
            max_damage = 40
            attack_value = 4
            terrain_usage = TerrainUsage.any
            can_cross_ferry = true
            boards_ferry = true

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

    function acquire_attack() {
        f.set_flag(FIGURE_FLAG_IN_ATTACK, true)
    }

    function find_tree() {
        f.set_animation_frame(0)
        f.wait_ticks = int16(int(f.wait_ticks) - 1)
        if (int(f.wait_ticks) > 0) {
            return
        }
        let tree = f.find_resource_tile(Resource.timber)
        if (!tree.valid) {
            f.poof()
            return
        }
        f.do_goto(tree, int(TerrainUsage.prefer_roads), -1, -1)
        f.advance_action(LumberjackAction.goto_resource)
    }

    function walk_to_tree() {
        if (f.do_goto(f.destination, int(TerrainUsage.prefer_roads), -1, -1)) {
            if (f.destination.can_harvest()) {
                f.advance_action(LumberjackAction.work)
            } else {
                f.wait_ticks = int16(0)
                f.advance_action(LumberjackAction.recalculate)
            }
        } elif (int(f.direction) == DIR_CAN_NOT_REACH) {
            f.kill()
        }
    }

    function carry_home() {
        if (f.return_home(TerrainUsage.prefer_roads, -1)) {
            f.home.store_resource(Resource.timber, gatherer_settings.timber_load)
            f.poof()
        } elif (int(f.direction) == DIR_CAN_NOT_REACH) {
            f.kill()
        }
    }

    function find_tree_if_ferry_refused() {
        if (int(f.action_state) == int(CommonAction.recalculate)) {
            f.advance_action(LumberjackAction.recalculate)
        }
    }

    function action() {
        if (f.in_attack) {
            f.fight()
            return
        }
        let state = int(f.action_state)
        if (state == ACTION_CORPSE || self.use_ferry(int(LumberjackAction.recalculate))) {
            return
        }
        if (state == int(LumberjackAction.recalculate) || state == int(LumberjackAction.created)) {
            self.find_tree()
        } elif (state == int(LumberjackAction.goto_resource)) {
            self.walk_to_tree()
            self.find_tree_if_ferry_refused()
        } elif (state == int(LumberjackAction.work)) {
            self.harvest(int(LumberjackAction.return_home))
        } elif (state == int(LumberjackAction.return_home)) {
            self.carry_home()
            self.find_tree_if_ferry_refused()
        } else {
            f.advance_action(LumberjackAction.recalculate)
            f.wait_ticks = int16(settings.lost_wait_ticks)
        }
    }

    function animation() {
        let state = int(f.action_state)
        if (f.in_attack) {
            f.set_default_animation()
        } elif (state == ACTION_CORPSE) {
            f.set_animation("death")
        } elif (state == int(LumberjackAction.work)) {
            f.set_animation("work")
        } elif (state == int(LumberjackAction.return_home)) {
            f.set_animation("back")
        } else {
            f.set_animation("walk")
        }
    }

    function action_phrase() : string {
        let state = int(f.action_state)
        if (state == int(LumberjackAction.created) || state == int(LumberjackAction.recalculate)
                || state == int(LumberjackAction.goto_resource) || state == int(LumberjackAction.work)) {
            return "lumberjack_hunting"
        } elif (state == int(LumberjackAction.return_home)) {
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
