module tax_windows

require building_info_window

struct TaxRateWindow : BuildingInfoWindow {
    function add_tax_rate(var ui : WindowParams) {
        ui {
            Label tax_level {
                pos = (px(29) / 2 + 40, 46)
                textfn = "tax_level_text"
                font = Font.normal_black_on_light
            }

            ArrowDown dec_tax { pos = (px(29) / 2 + 170, 38) }
            ArrowUp inc_tax { pos = (px(29) / 2 + 193, 38) }
        }
    }

    function tax_level_text() : string {
        return "{loc("#tax_rate_of")} {city().tax_percentage}%"
    }

    function on_dec_tax() {
        emit(event_finance_change_tax(value = -1))
    }

    function on_inc_tax() {
        emit(event_finance_change_tax(value = 1))
    }
}

[window(kind=building_info_window)]
struct TaxcollectorInfoWindow : TaxRateWindow {
    function config(var ui : WindowParams) {
        ui {
            first_advisor = Advisor.financial
            ui.add_related(BuildingType.tax_collector)
            ui.add_related(BuildingType.tax_collector_upgraded)

            OuterPanel background { size = (29, 17) }

            Text title {
                pos = (0, 12)
                size = (px(29), 20)
                text = "$\{text.0\}"
                font = Font.large_black_on_light
                align = "center"
            }

            ResourceIcon deben_icon {
                pos = (16, 46)
                resource = Resource.gold
            }

            self.add_tax_rate(ui)

            Text money_text {
                pos = (44, 44)
                wrap = px(26)
                font = Font.normal_black_on_light
            }

            Text warning_text {
                pos = (28, 66)
                font = Font.normal_black_on_light
            }

            Text building_desc {
                pos = (28, 86)
                text = "$\{text.1\}"
                wrap = px(27)
                font = Font.normal_black_on_light
                multiline = true
            }

            InnerPanel inner_panel {
                pos = (16, 136)
                size = (27, 5)
            }

            Image workers_img {
                pos = (30, 146)
                pack = Pack.general
                id = 134
                offset = 14
            }

            Text workers_text {
                pos = (55, 150)
                text = workers_line()
                font = Font.normal_black_on_dark
            }

            Text workers_desc {
                pos = (55, 165)
                font = Font.normal_black_on_dark
                multiline = true
                wrap = px(24)
            }

            ImageButton first_advisor {
                pos = (42, -1)
                size = (28, 28)
                pack = Pack.general
                id = 106
                onclick_event = "show_advisor"
            }

            Button show_overlay {
                margin = Margin(right = -64, bottom = -40)
                size = (23, 23)
                textfn = "overlay_text"
            }

            Button mothball {
                margin = Margin(right = -90, bottom = -40)
                size = (23, 23)
                textfn = "mothball_text"
            }

            HelpButton button_help {}
            CloseButton button_close {}
        }
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        let stored = game_feature("gameplay_change_new_tax_collection_system")
        let amount = stored ? int(b.deben_storage) : int(b.tax_income_or_storage)
        w.money_text.text = "{loc(group, 2)} {amount} {loc("#debens")}"
        w.warning_text.text = b.has_road_access ? loc(group, 0) : loc("#building_no_road_access")
        w.workers_desc.text = loc(group, by_share(b.worker_percentage, fixed_array(10, 9, 8, 7, 6, 5)))
        self.setup_advisors()
    }
}

[window(kind=building_info_window)]
struct InfoWindowPalace : TaxRateWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            first_advisor = Advisor.labor
            second_advisor = Advisor.ratings
            ui.add_related(BuildingType.village_palace)
            ui.add_related(BuildingType.town_palace)
            ui.add_related(BuildingType.city_palace)

            ResourceIcon resource_img {
                pos = (16, 36)
                resource = Resource.gold
            }

            Text vaults_hold {
                pos = (44, 43)
                font = Font.normal_black_on_light
            }

            self.add_tax_rate(ui)

            Text warning_text {
                pos = (32, 66)
                wrap = px(27)
                font = Font.normal_black_on_light
                multiline = true
            }

            self.add_workers_panel(ui, int2(16, 136), int2(27, 4), workers_line())

            Label text_visit {
                pos = (90, 238)
                font = Font.normal_black_on_light
                textfn = "visit_text"
            }
        }
    }

    function visit_text() : string {
        let labor = advisor_available(Advisor.labor)
        let ratings = advisor_available(Advisor.ratings)
        return labor == ratings ? "" : loc(68, labor ? 71 : 74)
    }

    function init(bid : int) {
        let b & = get_building(bid)
        w.vaults_hold.text = "{loc("#palace_vaults_hold")} {int(b.tax_income_or_storage)} {loc("#debens")}"
        w.warning_text.text = b.has_road_access ? "" : loc("#building_no_road_access")
        w.workers_desc.text = employment_note(b)
        self.setup_advisors()
    }
}
