module granary

require building_base
require building_config

[building(type=granary)]
struct Granary : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 4
            cost = (50, 70, 100, 200, 300)
            laborers = 20
            fire_risk = 0
            damage_risk = 5
            city_sound = "granary"
            overlay = Overlay.food_stocks
            labor_category = LaborCategory.infrastructure
            min_houses_coverage = 100
            info_sound = "Wavs/GRANARY1.wav"

            meta { text_id = 98; help_link = "message_building_granary" }
            flags { is_food = true; keeps_visitor_paths = true; perimeter_access = true }
            desirability { value = -8; step = 1; step_size = -2; radius = 4 }
            planner_update_rule { roads = true }

            animations {
                Anim preview { pack = Pack.general; id = 99 }
                Anim base { pack = Pack.general; id = 99 }
                Anim work { pack = Pack.spr_ambient; id = 47; max_frames = 23 }
                Anim resources { pack = Pack.general; id = 99; offset = 3 }
                Anim minimap { pack = Pack.general; id = 149; offset = 160 }
            }

            granary {
                begin_spot_pos = (110, -74)
                res_image_offsets = [(0, 0), (16, 9), (35, 18), (51, 26), (-16, 7), (1, 16), (20, 26), (37, 35)]
                min_workers_percent_for_tasks = 50
                min_workers_percent_for_accepting = 75
                min_workers_percent_for_getting = 100
                max_capacty_stored = 3200
                allow_food_types = 4
            }
        }
    }
}
