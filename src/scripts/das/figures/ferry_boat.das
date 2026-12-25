module ferry_boat

require service_walker
require figure_config

[figure(type=ferry_boat)]
struct FerryBoat : ServiceWalker {
    function config(var p : figure_ferry_boat_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 138, max_frames = 4, duration = 4)
            animations.swim = Anim(pack = Pack.spr_main, id = 138, max_frames = 4, duration = 4)
            animations.death = Anim(pack = Pack.spr_main, id = 139, max_frames = 8, loop = false)
            animations.idle = Anim(pack = Pack.spr_main, id = 140, max_frames = 1)
            animations.bubbles = Anim(pack = Pack.spr_ambient, id = 11, max_frames = 22, duration = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.ferry_boat))
            sounds.ferry_boat_ready = Sound(file = "ferry_boat_e01.wav", text = "#ferry_boat_ready")
            sounds.ferry_boat_going = Sound(file = "ferry_boat_e02.wav", text = "#ferry_boat_going")
            sounds.ferry_boat_at_destination = Sound(file = "ferry_boat_e03.wav", text = "#ferry_boat_at_destination")
            sounds.ferry_boat_returning = Sound(file = "ferry_boat_e04.wav", text = "#ferry_boat_returning")
            sounds.ferry_boat_waiting = Sound(file = "ferry_boat_e05.wav", text = "#ferry_boat_waiting")
            sounds.ferry_boat_disease_risk = Sound(file = "ferry_boat_disease_risk.wav", text = "#ferry_boat_disease_risk")
            sounds.ferry_boat_no_food_in_city = Sound(file = "ferry_boat_no_food_in_city.wav", text = "#ferry_boat_no_food_in_city")
            sounds.ferry_boat_city_have_no_army = Sound(file = "ferry_boat_city_have_no_army.wav", text = "#ferry_boat_city_have_no_army")
            sounds.ferry_boat_need_workers = Sound(file = "hunter_ostrich_need_workers.wav", text = "#hunter_ostrich_need_workers")
            sounds.ferry_boat_gods_are_angry = Sound(file = "ferry_boat_gods_are_angry.wav", text = "#ferry_boat_gods_are_angry")
            sounds.ferry_boat_city_is_bad = Sound(file = "hunter_ostrich_city_is_bad.wav", text = "#hunter_ostrich_city_is_bad")
            sounds.ferry_boat_much_unemployment = Sound(file = "hunter_ostrich_much_unemployment.wav", text = "#hunter_ostrich_much_unemployment")
            sounds.ferry_boat_low_entertainment = Sound(file = "ferry_boat_low_entertainment.wav", text = "#ferry_boat_low_entertainment")
            sounds.ferry_boat_city_is_good = Sound(file = "ferry_boat_city_is_good.wav", text = "#ferry_boat_city_is_good")
            sounds.ferry_boat_city_is_amazing = Sound(file = "ferry_boat_city_is_amazing.wav", text = "#ferry_boat_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.any
            sinking_ticks = uint16(33)
            bubbles_frames = uint16(23)
            slowness_min = uint8(2)
            slowness_step = uint8(10)
            tick_counter_limit = uint16(100)
        }
    }

    function action_phrase() : string {
        let action = int(f.action_state)
        if (action == int(FerryBoatAction.created) || action == int(FerryBoatAction.load_away)) {
            return "ferry_boat_ready"
        } elif (action == int(FerryBoatAction.going_to_destination)) {
            return "ferry_boat_going"
        } elif (action == int(FerryBoatAction.at_destination) || action == int(FerryBoatAction.unload_home)) {
            return "ferry_boat_at_destination"
        } elif (action == int(FerryBoatAction.returning)) {
            return "ferry_boat_returning"
        } elif (action == int(FerryBoatAction.waiting)) {
            return "ferry_boat_waiting"
        }
        return ""
    }

    function phrase_key() : string {
        var keys : array<string>
        let key = self.action_phrase()
        keys.add_if(!empty(key), key)
        keys.add_city_phrases("ferry_boat")
        keys.add_if(empty(keys), "ferry_boat_ready")
        return keys.pick("")
    }
}
