module industry_office

require building_base
require building_config
require game/city/industry_management

struct Config {
    size : int = 2
    papyrus_per_100_workers : int = 50
}

let settings = Config()

[building(type=industry_office)]
struct IndustryOffice : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = settings.size
            cost = (25, 40, 70, 120, 200)
            laborers = 10
            fire_risk = 3
            damage_risk = 2
            max_storage_amount = 100
            labor_category = LaborCategory.government
            info_sound = "Wavs/court_r.wav"
            build_menu_text = "#building_industry_office"
            info_title_id = "#building_industry_office"

            meta { text_id = 97; help_link = "message_game_concept_industry" }
            flags { is_administration = true }
            desirability { value = 2; step = 1; step_size = -1; radius = 3 }
            input { resource = Resource.papyrus }

            animations {
                Anim preview { pack = Pack.terrain; id = 21 }
                Anim base { pack = Pack.terrain; id = 21 }
                Anim minimap { pack = Pack.general; id = 149; offset = 160 }
            }
        }
    }

    function on_place_checks() {
        if (count_active_industry(Resource.papyrus) > 0 || yards_stored(Resource.papyrus) > 0) {
            return
        }
        show_construction_warning("#needs_papyrus")
        if (!can_produce_resource(Resource.papyrus)) {
            show_construction_warning("#build_papyrus_maker")
        }
        if (!can_import_resource(Resource.papyrus)) {
            show_construction_warning("#import_papyrus_trade_route")
        }
        if (!is_import_ordered(Resource.papyrus)) {
            show_construction_warning("#import_papyrus_overseer")
        }
    }

    function add_resource(resource : int; amount : int) {
        if (resource == int(Resource.papyrus)) {
            b.store_resource(Resource.papyrus, amount)
        }
    }

    function update_graphic() {
        b.base_on_place_update_tiles(0, 0)
        b.base_update_graphic()
    }

    function update_month() {
        b.base_update_month()
        let stored = b.stored_resource(Resource.papyrus)
        if (stored > 0) {
            b.consume_resource(Resource.papyrus, min(stored, b.num_workers * settings.papyrus_per_100_workers / 100))
        }
    }

    function ghost_preview(var p : PlannerPreview) {
        p.draw_range(p.tile, settings.size, MANAGEMENT_RADIUS)
        p.draw_allowed(p.pixel, settings.size * settings.size)
    }
}
