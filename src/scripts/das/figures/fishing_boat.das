module fishing_boat

require service_walker
require figure_config

[figure(type=fishing_boat)]
struct FishingBoat : ServiceWalker {
    function config(var p : figure_fishing_boat_static_params) {
        with (p) {
            animations.walk = Anim(pack = Pack.spr_main, id = 134, max_frames = 4, duration = 3)
            animations.swim = Anim(pack = Pack.spr_main, id = 134, max_frames = 4, duration = 3)
            animations.death = Anim(pack = Pack.spr_main, id = 136, max_frames = 8, loop = false)
            animations.work = Anim(pack = Pack.spr_main, id = 135, max_frames = 9, duration = 1)
            animations.idle = Anim(pack = Pack.spr_main, id = 137, max_frames = 1)
            animations.big_image = Anim(pack = Pack.unloaded, id = 25, offset = int(FigureType.fishing_boat))
            sounds.fishing_boat_ready = Sound(file = "fishing_e01.wav", text = "#fishing_boat_ready")
            sounds.fishing_boat_going_to_fish = Sound(file = "fishing_e02.wav", text = "#fishing_boat_going_to_fish")
            sounds.fishing_boat_fishing = Sound(file = "fishing_e03.wav", text = "#fishing_boat_fishing")
            sounds.fishing_boat_going_to_wharf = Sound(file = "fishing_e01.wav", text = "#fishing_boat_going_to_wharf")
            sounds.fishing_boat_at_wharf = Sound(file = "fishing_e01.wav", text = "#fishing_boat_at_wharf")
            sounds.fishing_boat_returning_with_fish = Sound(file = "fishing_e02.wav", text = "#fishing_boat_returning_with_fish")
            sounds.fishing_boat_looking_for_spot = Sound(file = "fishing_e02.wav", text = "#fishing_boat_looking_for_spot")
            sounds.fishing_boat_disease_risk = Sound(file = "fishing_boat_disease_risk.wav", text = "#fishing_boat_disease_risk")
            sounds.fishing_boat_no_food_in_city = Sound(file = "fishing_boat_no_food_in_city.wav", text = "#fishing_boat_no_food_in_city")
            sounds.fishing_boat_city_have_no_army = Sound(file = "fishing_boat_city_have_no_army.wav", text = "#fishing_boat_city_have_no_army")
            sounds.fishing_boat_need_workers = Sound(file = "fishing_boat_need_workers.wav", text = "#fishing_boat_need_workers")
            sounds.fishing_boat_gods_are_angry = Sound(file = "fishing_boat_gods_are_angry.wav", text = "#fishing_boat_gods_are_angry")
            sounds.fishing_boat_city_is_bad = Sound(file = "fishing_boat_city_is_bad.wav", text = "#fishing_boat_city_is_bad")
            sounds.fishing_boat_much_unemployment = Sound(file = "fishing_boat_much_unemployment.wav", text = "#fishing_boat_much_unemployment")
            sounds.fishing_boat_low_entertainment = Sound(file = "fishing_boat_low_entertainment.wav", text = "#fishing_boat_low_entertainment")
            sounds.fishing_boat_city_is_good = Sound(file = "fishing_boat_city_is_good.wav", text = "#fishing_boat_city_is_good")
            sounds.fishing_boat_city_is_amazing = Sound(file = "fishing_boat_city_is_amazing.wav", text = "#fishing_boat_city_is_amazing")
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.any
            fish_per_trip = uint16(50)
            fishing_time_base = uint16(200)
            fishing_time_multiplier = uint8(1)
        }
    }

    function action_phrase() : string {
        let action = int(f.action_state)
        if (action == int(FishingBoatAction.created)) {
            return "fishing_boat_ready"
        } elif (action == int(FishingBoatAction.going_to_fish)) {
            return "fishing_boat_going_to_fish"
        } elif (action == int(FishingBoatAction.fishing)) {
            return "fishing_boat_fishing"
        } elif (action == int(FishingBoatAction.going_to_wharf)) {
            return "fishing_boat_going_to_wharf"
        } elif (action == int(FishingBoatAction.at_wharf)) {
            return "fishing_boat_at_wharf"
        } elif (action == int(FishingBoatAction.returning_with_fish)) {
            return "fishing_boat_returning_with_fish"
        } elif (action == int(FishingBoatAction.random_fpoint) || action == int(FishingBoatAction.find_random_wharf_for_return)
                || action == int(FishingBoatAction.return_to_random_wharf)) {
            return "fishing_boat_looking_for_spot"
        }
        return ""
    }

    function phrase_key() : string {
        let key = self.action_phrase()
        return empty(key) ? city_phrase("fishing_boat", "fishing_boat_ready") : key
    }
}
