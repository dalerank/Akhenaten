module food_mill

require store_tasks

struct Config {
    size : int = 3
    workers_for_tasks : int = 50
    least_goods_to_get : uint = 100u
}

let settings = Config()

function wants_food(var mill : Building) : bool {
    if (mill.worker_percentage < settings.workers_for_tasks || mill.empties_all || mill.store_room <= 0) {
        return false
    }
    for (food in foods) {
        let elsewhere = uint(goods_to_get(food) - mill.stock(food)) & 0xFFFFu
        if (mill.is_getting(food) && elsewhere > settings.least_goods_to_get) {
            return true
        }
    }
    return false
}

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
            }
        }
    }

    function ghost_preview(var p : PlannerPreview) {
        p.draw_allowed(p.pixel, settings.size * settings.size)
    }

    function spawn_figure() {
        if (!game_feature("gameplay_enhanced_food_mill")) {
            return
        }
        b.check_labor_problem()
        let road = b.road_access_tile()
        if (!road.valid) {
            return
        }
        b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        if (!has_store_cart(*b, BuildingSlot.service) && wants_food(*b)) {
            send_store_cart(*b, BuildingSlot.service, road, StoreTask())
        }
    }
}
