module funeral_walker

require service_walker
require figure_config

[figure(type=funeral_walker)]
struct FuneralWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 116, max_frames = 12)
            animations.death = Anim(pack = Pack.spr_main, id = 117, max_frames = 8, loop = false)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.funeral_walker))
            sounds.funeral_walker_ready = Sound(file = "funeral_walker_ready.wav", text = "#funeral_walker_ready")
            sounds.funeral_walker_going_to_tomb = Sound(file = "funeral_walker_going_to_tomb.wav", text = "#funeral_walker_going_to_tomb")
            sounds.funeral_walker_arrived = Sound(file = "funeral_walker_arrived.wav", text = "#funeral_walker_arrived")
            sounds.funeral_walker_lost_path = Sound(file = "funeral_walker_lost_path.wav", text = "#funeral_walker_lost_path")
            sounds.funeral_walker_disease_risk = Sound(file = "funeral_walker_disease_risk.wav", text = "#funeral_walker_disease_risk")
            sounds.funeral_walker_no_food_in_city = Sound(file = "funeral_walker_no_food_in_city.wav", text = "#funeral_walker_no_food_in_city")
            sounds.funeral_walker_city_have_no_army = Sound(file = "funeral_walker_city_have_no_army.wav", text = "#funeral_walker_city_have_no_army")
            sounds.funeral_walker_need_workers = Sound(file = "funeral_walker_need_workers.wav", text = "#funeral_walker_need_workers")
            sounds.funeral_walker_gods_are_angry = Sound(file = "funeral_walker_gods_are_angry.wav", text = "#funeral_walker_gods_are_angry")
            sounds.funeral_walker_city_is_bad = Sound(file = "funeral_walker_city_is_bad.wav", text = "#funeral_walker_city_is_bad")
            sounds.funeral_walker_much_unemployment = Sound(file = "funeral_walker_much_unemployment.wav", text = "#funeral_walker_much_unemployment")
            sounds.funeral_walker_low_entertainment = Sound(file = "funeral_walker_low_entertainment.wav", text = "#funeral_walker_low_entertainment")
            sounds.funeral_walker_city_is_good = Sound(file = "funeral_walker_city_is_good.wav", text = "#funeral_walker_city_is_good")
            sounds.funeral_walker_city_is_amazing = Sound(file = "funeral_walker_city_is_amazing.wav", text = "#funeral_walker_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.any
            can_cross_ferry = true
        }
    }

    function action_phrase() : string {
        let action = int(f.action_state)
        if (action == int(FuneralWalkerAction.created)) {
            return "funeral_walker_ready"
        } elif (action == int(FuneralWalkerAction.going_to_tomb)) {
            return "funeral_walker_going_to_tomb"
        } elif (action == int(FuneralWalkerAction.arrived)) {
            return "funeral_walker_arrived"
        } elif (action == int(FuneralWalkerAction.abort)) {
            return "funeral_walker_lost_path"
        }
        return ""
    }

    function phrase_key() : string {
        let key = self.action_phrase()
        return empty(key) ? city_phrase("funeral_walker", "funeral_walker_ready") : key
    }
}
