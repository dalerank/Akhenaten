module slave_walker

require malcontent
require figure_config

[figure(type=slave)]
struct SlaveWalker : MalcontentWalker {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 45, max_frames = 12)
            animations.cart = Anim(pack = Pack.spr_main, id = 52, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.slave))
            sounds.slave_break_our_chains = Sound(file = "slave_break_our_chains.wav", text = "#slave_break_our_chains")
            sounds.slave_tax_too_high = Sound(file = "slave_tax_too_high.wav", text = "#slave_tax_too_high")
            sounds.slave_wages_too_low = Sound(file = "slave_wages_too_low.wav", text = "#slave_wages_too_low")
            sounds.slave_no_jobs = Sound(file = "slave_no_jobs.wav", text = "#slave_no_jobs")
            sounds.slave_no_food_in_city = Sound(file = "slave_no_food_in_city.wav", text = "#slave_no_food_in_city")
            sounds.slave_city_have_no_army = Sound(file = "slave_city_have_no_army.wav", text = "#slave_city_have_no_army")
            sounds.slave_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.slave_gods_are_angry = Sound(file = "slave_gods_are_angry.wav", text = "#slave_gods_are_angry")
            sounds.slave_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.slave_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.slave_low_entertainment = Sound(file = "slave_low_entertainment.wav", text = "#slave_low_entertainment")
            sounds.slave_city_is_good = Sound(file = "slave_city_is_good.wav", text = "#slave_city_is_good")
            sounds.slave_city_is_amazing = Sound(file = "slave_city_is_amazing.wav", text = "#slave_city_is_amazing")
            category = FigureCategory.native
            max_damage = 10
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
