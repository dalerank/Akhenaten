module lumberjack_walker

require service_walker
require figure_config

[figure(type=lumberjack)]
struct LumberjackWalker : ServiceWalker {
    function config(var p : figure_lumberjack_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 73, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 74, max_frames = 8, loop = false)
            animations.work = Anim(pack = Pack.spr_main, id = 75, max_frames = 12)
            animations.back = Anim(pack = Pack.spr_main, id = 76, max_frames = 12)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.lumberjack))
            sounds.lumberjack_hunting = Sound(file = "woodcutter_e01.wav", text = "#lumberjack_hunting")
            sounds.lumberjack_back = Sound(file = "woodcutter_e02.wav", text = "#lumberjack_back")
            sounds.lumberjack_disease_risk = Sound(file = "lumberjack_disease_risk.wav", text = "#lumberjack_disease_risk")
            sounds.lumberjack_no_food_in_city = Sound(file = "lumberjack_no_food_in_city.wav", text = "#lumberjack_no_food_in_city")
            sounds.lumberjack_city_have_no_army = Sound(file = "lumberjack_city_have_no_army.wav", text = "#lumberjack_city_have_no_army")
            sounds.lumberjack_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.lumberjack_gods_are_angry = Sound(file = "lumberjack_gods_are_angry.wav", text = "#lumberjack_gods_are_angry")
            sounds.lumberjack_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.lumberjack_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.lumberjack_low_entertainment = Sound(file = "lumberjack_low_entertainment.wav", text = "#lumberjack_low_entertainment")
            sounds.lumberjack_city_is_good = Sound(file = "lumberjack_city_is_good.wav", text = "#lumberjack_city_is_good")
            sounds.lumberjack_city_is_amazing = Sound(file = "lumberjack_city_is_amazing.wav", text = "#lumberjack_city_is_amazing")
            category = FigureCategory.armed
            max_damage = 40
            attack_value = 4
            terrain_usage = TerrainUsage.any
            can_cross_ferry = true
            boards_ferry = true
            max_amount = 25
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
