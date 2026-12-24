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
        with (p) {
            animations.preview = Anim(pack = Pack.terrain, id = 21)
            animations.base = Anim(pack = Pack.terrain, id = 21)
            animations.minimap = Anim(pack = Pack.general, id = 149, offset = 160)
            building_size = settings.size
            min_houses_coverage = 100
            labor_category = LaborCategory.food_production
            meta.text_id = 98
            meta.help_link = "message_building_granary"
            info_sound = "Wavs/MARKET.WAV"
            build_menu_text = "#building_food_mill"
            info_title_id = "#building_food_mill"
            cost.set(40, 60, 100, 150, 250)
            desirability.value.set(-2)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(4)
            laborers.set(12)
            fire_risk.set(3)
            damage_risk.set(2)
            flags.is_food = true
            flags.keeps_visitor_paths = true
        }
        with (p.food_mill()) {
            max_capacity_stored = uint16(1600)
            max_per_type = uint16(800)
            max_search_distance = uint8(40)
            min_workers_percent_for_tasks = uint8(50)
        }
    }

    function ghost_preview(var p : PlannerPreview) {
        p.draw_allowed(p.pixel, settings.size * settings.size)
    }
}
