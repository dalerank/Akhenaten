module palace

require building_base public
require building_config public

struct Config {
    min_houses : int = 50
    work_percentage : int = 50
    tooltip_width : int = 220
    tooltip_line : int = 14
    tooltip_value_x : int = 180
}

let settings = Config()

struct Palace : BuildingBase {
    function palace_config(var p : building_static_params) {
        p {
            labor_category = LaborCategory.government
            info_sound = "Wavs/palace.wav"

            meta { text_id = 105; help_link = "message_building_palace" }
            flags {
                is_palace = true
                is_administration = true
                keeps_visitor_paths = true
                work_anim = true
                draw_normal_anim = true
            }
            needs { groundwater = true }
            planner_update_rule { unique_building = true }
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

    function tooltip_pos(mouse_x, mouse_y, height : int) : int2 {
        let width = settings.tooltip_width
        let x = mouse_x < width + 20 ? mouse_x + 20 : mouse_x - width - 20
        if (mouse_y < 200) {
            return int2(x, mouse_y + 10)
        }
        return int2(x, mouse_y + height - 32 > screen_height() ? screen_height() - height : mouse_y - 32)
    }

    function draw_tooltip_line(row : int; key : string; value : string) {
        let y = 5 + row * settings.tooltip_line
        label_colored(loc(key), int2(5, y), Font.small_shaded, COLOR_TOOLTIP_TEXT)
        label_colored(value, int2(settings.tooltip_value_x, y), Font.small_shaded, COLOR_TOOLTIP_TEXT)
    }

    function draw_tooltip(mouse_x : int; mouse_y : int) {
        let size = int2(settings.tooltip_width, 5 * settings.tooltip_line + 10)
        begin_widget(self.tooltip_pos(mouse_x, mouse_y, size.y))
        fill_rect(int2(0), size, COLOR_TOOLTIP_FILL)
        border(int2(0), size, COLOR_TOOLTIP_BORDER)
        self.draw_tooltip_line(0, "#TR_PALACE_TOOLTIP_UNEMPLOYMENT", "{city().unemployment_percentage}%")
        self.draw_tooltip_line(1, "#TR_PALACE_TOOLTIP_CULTURE_RATING", "{city().culture_rating}")
        self.draw_tooltip_line(2, "#TR_PALACE_TOOLTIP_PROSPERITY_RATING", "{city().prosperity_rating}")
        self.draw_tooltip_line(3, "#TR_PALACE_TOOLTIP_MONUMENT_RATING", "{city().monument_rating}")
        self.draw_tooltip_line(4, "#TR_PALACE_TOOLTIP_KINGDOM_RATING", "{city().kingdom_rating}")
        end_widget()
    }
}
