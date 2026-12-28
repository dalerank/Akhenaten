module rioter_walker

require malcontent
require figure_config

enum Action {
    created = 120
    moving = 121
    attack = 124
}

struct Config {
    gather_ticks : int = 160
}

let settings = Config()

[figure(type=rioter)]
struct RioterWalker : MalcontentWalker {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.crime
            category = FigureCategory.criminal
            max_damage = 12
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 29; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 30; max_frames = 8; loop = false }
                Anim attack { pack = Pack.spr_main; id = 31; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.rioter) }
            }

            sounds {
                Sound rioter_burn_it_down { file = "rioter_burn_it_down.wav"; text = "#rioter_burn_it_down" }
                Sound rioter_tax_too_high { file = "rioter_tax_too_high.wav"; text = "#rioter_tax_too_high" }
                Sound rioter_wages_too_low { file = "rioter_wages_too_low.wav"; text = "#rioter_wages_too_low" }
                Sound rioter_no_jobs { file = "rioter_no_jobs.wav"; text = "#rioter_no_jobs" }
                Sound rioter_no_food_in_city { file = "rioter_no_food_in_city.wav"; text = "#rioter_no_food_in_city" }
                Sound rioter_city_have_no_army { file = "rioter_city_have_no_army.wav"; text = "#rioter_city_have_no_army" }
                Sound rioter_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound rioter_gods_are_angry { file = "rioter_gods_are_angry.wav"; text = "#rioter_gods_are_angry" }
                Sound rioter_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound rioter_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound rioter_low_entertainment { file = "rioter_low_entertainment.wav"; text = "#rioter_low_entertainment" }
                Sound rioter_city_is_good { file = "rioter_city_is_good.wav"; text = "#rioter_city_is_good" }
                Sound rioter_city_is_amazing { file = "rioter_city_is_amazing.wav"; text = "#rioter_city_is_amazing" }
            }
        }
    }

    function head_to_target() {
        if (!f.head_to_riot_target()) {
            f.poof()
        }
    }

    function gather() {
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        if (int(f.wait_ticks) >= settings.gather_ticks) {
            f.advance_action(int(Action.moving))
            self.head_to_target()
        }
    }

    function march() {
        f.move_ticks(1)
        let direction = int(f.direction)
        if (direction == DIR_NONE) {
            self.head_to_target()
        } elif (direction == DIR_REROUTE || direction == DIR_CAN_NOT_REACH) {
            f.advance_action(int(Action.created))
            f.route_remove()
        }
    }

    function action() {
        f.count_rioter()
        let state = int(f.action_state)
        if (state == int(Action.created)) {
            self.gather()
        } elif (state == int(Action.moving)) {
            self.march()
        }
    }

    function animation() {
        let state = int(f.action_state)
        if (state == ACTION_CORPSE) {
            f.set_animation("death")
        } elif (state == int(Action.attack)) {
            f.set_animation("attack")
        } else {
            f.set_animation("walk")
        }
    }

    function phrase_key() : string {
        let grievance = self.complaint("rioter")
        if (!empty(grievance)) {
            return grievance
        }
        var keys : array<string>
        keys.push("rioter_burn_it_down")
        self.add_gossip(keys, "rioter")
        return keys.pick("")
    }
}
