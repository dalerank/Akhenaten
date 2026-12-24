module tomb_robber_walker

require malcontent
require figure_config

[figure(type=tomb_rober)]
struct TombRobberWalker : MalcontentWalker {
    function config(var p : figure_static_params) {
        with (p) {
            overlay = Overlay.crime
            animations.walk = Anim(pack = Pack.spr_main, id = 32, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 33, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.tomb_rober))
            sounds.tomb_robber_gold_should_be_for_living = Sound(file = "robber_e01.wav", text = "#tomb_robber_gold_should_be_for_living")
            sounds.tomb_robber_just_think_of_the_fortune = Sound(file = "robber_e02.wav", text = "#tomb_robber_just_think_of_the_fortune")
            sounds.tomb_robber_tax_too_high = Sound(file = "robber_tax_too_high.wav", text = "#tomb_robber_tax_too_high")
            sounds.tomb_robber_wages_too_low = Sound(file = "robber_wages_too_low.wav", text = "#tomb_robber_wages_too_low")
            sounds.tomb_robber_no_jobs = Sound(file = "robber_no_jobs.wav", text = "#tomb_robber_no_jobs")
            sounds.tomb_robber_no_food_in_city = Sound(file = "robber_no_food_in_city.wav", text = "#tomb_robber_no_food_in_city")
            sounds.tomb_robber_city_have_no_army = Sound(file = "robber_city_have_no_army.wav", text = "#tomb_robber_city_have_no_army")
            sounds.tomb_robber_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.tomb_robber_gods_are_angry = Sound(file = "robber_gods_are_angry.wav", text = "#tomb_robber_gods_are_angry")
            sounds.tomb_robber_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.tomb_robber_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.tomb_robber_low_entertainment = Sound(file = "robber_low_entertainment.wav", text = "#tomb_robber_low_entertainment")
            sounds.tomb_robber_city_is_good = Sound(file = "robber_city_is_good.wav", text = "#tomb_robber_city_is_good")
            sounds.tomb_robber_city_is_amazing = Sound(file = "robber_city_is_amazing.wav", text = "#tomb_robber_city_is_amazing")
            category = FigureCategory.criminal
            max_damage = 10
            speed_mult = uint8(2)
            terrain_usage = TerrainUsage.any
        }
    }

    function action_phrase() : string {
        let action = int(f.action_state)
        if (action == int(TombRobberAction.created) || action == int(TombRobberAction.going_to_tomb)) {
            return "tomb_robber_gold_should_be_for_living"
        } elif (action == int(TombRobberAction.stealing) || action == int(TombRobberAction.fleeing)
                || action == int(TombRobberAction.caught)) {
            return "tomb_robber_just_think_of_the_fortune"
        }
        return ""
    }

    function phrase_key() : string {
        let problem = self.complaint("tomb_robber")
        if (!empty(problem)) {
            return problem
        }
        let key = self.action_phrase()
        if (!empty(key)) {
            return key
        }
        var keys : array<string>
        keys.push("tomb_robber_gold_should_be_for_living")
        keys.push("tomb_robber_just_think_of_the_fortune")
        self.add_gossip(keys, "tomb_robber")
        return keys.pick("")
    }
}
