module fishing_boat

require service_walker
require figure_config

[figure(type=fishing_boat)]
struct FishingBoat : ServiceWalker {
    function config(var p : figure_fishing_boat_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 20
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 134; max_frames = 4; duration = 3 }
                Anim swim { pack = Pack.spr_main; id = 134; max_frames = 4; duration = 3 }
                Anim death { pack = Pack.spr_main; id = 136; max_frames = 8; loop = false }
                Anim work { pack = Pack.spr_main; id = 135; max_frames = 9; duration = 1 }
                Anim idle { pack = Pack.spr_main; id = 137; max_frames = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.fishing_boat) }
            }

            sounds {
                Sound fishing_boat_ready { file = "fishing_e01.wav"; text = "#fishing_boat_ready" }
                Sound fishing_boat_going_to_fish { file = "fishing_e02.wav"; text = "#fishing_boat_going_to_fish" }
                Sound fishing_boat_fishing { file = "fishing_e03.wav"; text = "#fishing_boat_fishing" }
                Sound fishing_boat_going_to_wharf { file = "fishing_e01.wav"; text = "#fishing_boat_going_to_wharf" }
                Sound fishing_boat_at_wharf { file = "fishing_e01.wav"; text = "#fishing_boat_at_wharf" }
                Sound fishing_boat_returning_with_fish { file = "fishing_e02.wav"; text = "#fishing_boat_returning_with_fish" }
                Sound fishing_boat_looking_for_spot { file = "fishing_e02.wav"; text = "#fishing_boat_looking_for_spot" }
                Sound fishing_boat_disease_risk { file = "fishing_boat_disease_risk.wav"; text = "#fishing_boat_disease_risk" }
                Sound fishing_boat_no_food_in_city { file = "fishing_boat_no_food_in_city.wav"; text = "#fishing_boat_no_food_in_city" }
                Sound fishing_boat_city_have_no_army { file = "fishing_boat_city_have_no_army.wav"; text = "#fishing_boat_city_have_no_army" }
                Sound fishing_boat_need_workers { file = "fishing_boat_need_workers.wav"; text = "#fishing_boat_need_workers" }
                Sound fishing_boat_gods_are_angry { file = "fishing_boat_gods_are_angry.wav"; text = "#fishing_boat_gods_are_angry" }
                Sound fishing_boat_city_is_bad { file = "fishing_boat_city_is_bad.wav"; text = "#fishing_boat_city_is_bad" }
                Sound fishing_boat_much_unemployment { file = "fishing_boat_much_unemployment.wav"; text = "#fishing_boat_much_unemployment" }
                Sound fishing_boat_low_entertainment { file = "fishing_boat_low_entertainment.wav"; text = "#fishing_boat_low_entertainment" }
                Sound fishing_boat_city_is_good { file = "fishing_boat_city_is_good.wav"; text = "#fishing_boat_city_is_good" }
                Sound fishing_boat_city_is_amazing { file = "fishing_boat_city_is_amazing.wav"; text = "#fishing_boat_city_is_amazing" }
            }

            fish_per_trip = 50
            fishing_time_base = 200
            fishing_time_multiplier = 1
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
