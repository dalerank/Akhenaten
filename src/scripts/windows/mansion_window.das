module mansion_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowMansion : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            first_advisor = Advisor.kingdom
            ui.add_related(BuildingType.personal_mansion)
            ui.add_related(BuildingType.family_mansion)
            ui.add_related(BuildingType.dynasty_mansion)

            OuterPanel background { size = (29, 20) }

            Text title {
                pos = (0, 16)
                size = (px(29), 20)
                text = "$\{building.name\}"
                font = Font.large_black_on_light
                align = "center"
            }

            Button change_salary {
                margin = Margin(centerx = -200, top = 70)
                size = (400, 30)
                textfn = "salary_text"
                font = Font.normal_black_on_dark
            }

            ResourceIcon resource_img {
                pos = (16, 44)
                resource = Resource.gold
            }

            Text savings_hold {
                pos = (44, 44)
                font = Font.normal_black_on_light
            }

            Text warning_text {
                pos = (32, 106)
                text = "$\{text.1\}"
                wrap = px(27)
                font = Font.normal_black_on_light
                multiline = true
            }

            Text salary_info {
                pos = (32, 150)
                text = "$\{text.5\}"
                font = Font.normal_black_on_light
                wrap = px(25)
                multiline = true
            }

            ImageButton first_advisor {
                pos = (40, -1)
                size = (28, 28)
                pack = Pack.general
                id = 106
                onclick_event = "show_advisor"
            }

            HelpButton button_help {}
            CloseButton button_close {}
        }
    }

    function salary_text() : string {
        return "{loc(52, player_salary_rank() + 4)} {player_salary_amount()} {loc(52, 3)}"
    }

    function on_change_salary() {
        emit(event_show_window(id = "set_salary_window_mansion"))
    }

    function init(bid : int) {
        let b & = get_building(bid)
        w.warning_text.text = b.has_road_access ? "" : loc("#building_no_road_access")
        w.change_salary.readonly = city().mission_won
        w.savings_hold.text = "{loc(b.meta_text_id, 2)} {int(b.tax_income_or_storage)} Db"
        self.setup_advisors()
    }
}
