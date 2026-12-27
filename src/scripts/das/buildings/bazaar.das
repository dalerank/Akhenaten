module bazaar

require building_base
require building_config

[building(type=bazaar)]
struct Bazaar : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 2
            cost = (8, 15, 30, 50, 100)
            laborers = 5
            fire_risk = 4
            damage_risk = 2
            min_houses_coverage = 50
            overlay = Overlay.bazaar_access
            info_sound = "Wavs/MARKET.WAV"
            city_sound = "market"

            meta { text_id = 97; help_link = "message_bazaar_history" }
            flags { is_food = true; keeps_visitor_paths = true }
            desirability { value = -2; step = 1; step_size = 1; radius = 6 }

            animations {
                Anim preview { pack = Pack.general; id = 22 }
                Anim base { pack = Pack.general; id = 22 }
                Anim base_work { pack = Pack.general; id = 22 }
                Anim fancy { pack = Pack.general; id = 45 }
                Anim fancy_work { pack = Pack.general; id = 45 }
                Anim minimap { pack = Pack.general; id = 149; offset = 160 }
            }

            bazaar {
                max_search_distance = 40
                max_buyers = 2
                fancy_treshold_desirability = 30
                food_variety_target = 2
                minimal_pick_food_amount = 1
                pick_food_below = (600, 400, 200, 100)
                pick_good_below = (150, 100, 50, 25)
            }
        }
    }
}
