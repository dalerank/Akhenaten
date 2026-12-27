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
        with (p) {
            animations.preview = Anim(pack = Pack.terrain, id = 21)
            animations.base = Anim(pack = Pack.terrain, id = 21)
            animations.minimap = Anim(pack = Pack.general, id = 149, offset = 160)
            input.resource = Resource.papyrus
            max_storage_amount = 100
            building_size = settings.size
            labor_category = LaborCategory.government
            meta.text_id = 97
            meta.help_link = "message_game_concept_industry"
            info_sound = "Wavs/forum.WAV"
            build_menu_text = "#building_industry_office"
            info_title_id = "#building_industry_office"
            cost.set(25, 40, 70, 120, 200)
            desirability.value.set(2)
            desirability.step.set(1)
            desirability.step_size.set(-1)
            desirability.radius.set(3)
            laborers.set(10)
            fire_risk.set(3)
            damage_risk.set(2)
            flags.is_administration = true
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
