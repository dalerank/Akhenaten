module slave_walker

require malcontent
require figure_config

[figure(type=slave)]
struct SlaveWalker : MalcontentWalker {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.native
            max_damage = 10

            animations {
                Anim walk { pack = Pack.spr_main; id = 45; max_frames = 12 }
                Anim cart { pack = Pack.spr_main; id = 52; max_frames = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.slave) }
            }

            sounds {
                Sound slave_break_our_chains { file = "slave_break_our_chains.wav"; text = "#slave_break_our_chains" }
                Sound slave_tax_too_high { file = "slave_tax_too_high.wav"; text = "#slave_tax_too_high" }
                Sound slave_wages_too_low { file = "slave_wages_too_low.wav"; text = "#slave_wages_too_low" }
                Sound slave_no_jobs { file = "slave_no_jobs.wav"; text = "#slave_no_jobs" }
                Sound slave_no_food_in_city { file = "slave_no_food_in_city.wav"; text = "#slave_no_food_in_city" }
                Sound slave_city_have_no_army { file = "slave_city_have_no_army.wav"; text = "#slave_city_have_no_army" }
                Sound slave_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound slave_gods_are_angry { file = "slave_gods_are_angry.wav"; text = "#slave_gods_are_angry" }
                Sound slave_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound slave_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound slave_low_entertainment { file = "slave_low_entertainment.wav"; text = "#slave_low_entertainment" }
                Sound slave_city_is_good { file = "slave_city_is_good.wav"; text = "#slave_city_is_good" }
                Sound slave_city_is_amazing { file = "slave_city_is_amazing.wav"; text = "#slave_city_is_amazing" }
            }
        }
    }

    function phrase_key() : string {
        let problem = self.complaint("slave")
        if (!empty(problem)) {
            return problem
        }
        var keys : array<string>
        keys.push("slave_break_our_chains")
        self.add_gossip(keys, "slave")
        return keys.pick("")
    }
}
