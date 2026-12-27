module food_mill

require building_base
require building_config

struct Config {
    size : int = 3
}

let settings = Config()

[building(type=food_mill)]
struct FoodMill : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = settings.size
            cost = (40, 60, 100, 150, 250)
            laborers = 12
            fire_risk = 3
            damage_risk = 2
            min_houses_coverage = 100
            labor_category = LaborCategory.food_production
            info_sound = "Wavs/MARKET.WAV"
            build_menu_text = "#building_food_mill"
            info_title_id = "#building_food_mill"

            meta { text_id = 98; help_link = "message_building_granary" }
            flags { is_food = true; keeps_visitor_paths = true }
            desirability { value = -2; step = 1; step_size = 1; radius = 4 }

            animations {
                Anim preview { pack = Pack.terrain; id = 21 }
                Anim base { pack = Pack.terrain; id = 21 }
                Anim minimap { pack = Pack.general; id = 149; offset = 160 }
            }

            food_mill {
                max_capacity_stored = 1600
                max_per_type = 800
                max_search_distance = 40
                min_workers_percent_for_tasks = 50
            }
        }
    }

    function ghost_preview(var p : PlannerPreview) {
        p.draw_allowed(p.pixel, settings.size * settings.size)
    }
}
