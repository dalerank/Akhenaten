module palace

require building_base public
require building_config public

struct Config {
    min_houses : int = 50
    work_percentage : int = 50
}

let settings = Config()

struct Palace : BuildingBase {
    function palace_config(var p : building_static_params) {
        with (p) {
            labor_category = LaborCategory.government
            planner_update_rule.unique_building = true
            meta.text_id = 105
            meta.help_link = "message_building_palace"
            info_sound = "Wavs/palace.wav"
            needs.groundwater = true
            flags.is_palace = true
            flags.is_administration = true
            flags.keeps_visitor_paths = true
            flags.work_anim = true
            flags.draw_normal_anim = true
        }
    }

    function spawn_figure() {
        b.common_spawn_figure_trigger(settings.min_houses, BuildingSlot.service)
    }

    function add_gold(amount : int; figure_id : int) {
        let source = figure_home_type(figure_id)
        if (source == BuildingType.gold_mine) {
            self.store_gold(amount, FinanceRequestType.gold_delivered)
        } elif (source == BuildingType.tax_collector || source == BuildingType.tax_collector_upgraded) {
            self.store_gold(amount, FinanceRequestType.tax_collected)
        }
    }

    function store_gold(amount : int; request : FinanceRequestType) {
        b.store_resource(Resource.gold, amount)
        finance_request(request, amount)
    }

    function update_animation() {
        b.base_update_animation()
        b.play_animation = b.worker_percentage > settings.work_percentage
    }
}
