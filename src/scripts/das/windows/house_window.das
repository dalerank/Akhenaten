module house_window

require building_info_window
require bazaar_window
require house_needs

[window(kind=building_info_window)]
struct InfoWindowHouse : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            check_fn = "is_shown"
            help_id = "message_housing_and_desirability"

            OuterPanel background { size = (29, 23) }

            Text title {
                pos = (0, 16)
                size = (px(28), px(1))
                font = Font.large_black_on_light
                align = "center"
            }

            Text evolve_reason {
                pos = (32, 40)
                size = (px(27), -1)
                font = Font.normal_black_on_light
                rich = true
                wrap = px(27)
                scroll = false
            }

            add_stock_rows(ui, 95, 100, 120, 124)

            InnerPanel tenants_panel {
                pos = (16, 148)
                size = (27, 10)
            }

            Image people_icon {
                pos = (34, 154)
                pack = Pack.general
                id = 134
                offset = 13
            }

            Text people_text {
                pos = (64, 164)
                font = Font.normal_black_on_dark
            }

            Text tax_info {
                pos = (36, 194)
                font = Font.normal_black_on_dark
            }

            for (id, y in fixed_array("happiness_info", "additional_info"), fixed_array(214, 234)) {
                Text "{id}" {
                    pos = (36, y)
                    font = Font.normal_black_on_dark
                    multiline = true
                    wrap = px(27)
                }
            }

            CloseButton button_close {}
            HelpButton button_help {}
        }
    }

    function is_shown() : bool {
        let b & = object_info().building
        return b.house != null && !b.is_vacant_lot
    }

    function init(bid : int) {
        log_marker("window_show:info_window_house")
        let b & = get_building(bid)
        w.title.text = loc(29, b.house_level)
        w.additional_info.text = self.health_note(b)
        if (b.house_population <= 0) {
            self.show_empty_house(b)
            return
        }
        w.evolve_reason.text = evolve_reason(b)
        for (slot in 0..4) {
            let food = city_allowed_foods(slot)
            w.element("food{slot}_icon").resource = food
            w.element("food{slot}_text").text = food == Resource.none ? "" : " {b.house_food(slot)}"
        }
        for (good, slot in market_goods(), 0..4) {
            w.element("good{slot}_icon").resource = good
            w.element("good{slot}_text").text = "{b.house_good(slot)}"
        }
        w.people_text.text = self.people_note(b)
        w.tax_info.text = b.house.tax_coverage > 0 ? "{loc(127, 24)} {b.tax_income_deben} {loc(127, 25)}" : loc(127, 23)
        w.happiness_info.text = loc(127, happiness_text(b.house.happiness))
    }

    function show_empty_house(b : Building) {
        if (b.house.frog_infest_days <= 0 && !b.has_plague) {
            return
        }
        w.people_text.text = loc(66, b.has_plague ? 148 : 172)
        for (id in fixed_array("evolve_reason", "tax_info", "happiness_info")) {
            w.element(id).text = ""
        }
        for (slot in 0..4) {
            w.element("food{slot}_text").text = ""
            w.element("good{slot}_text").text = ""
        }
    }

    function people_note(b : Building) : string {
        let room = b.house_room
        let note = (
            room < 0 ? "{-room} {loc(127, 21)}"
            : room > 0 ? "{loc(127, 22)} {room}"
            : "no rooms"
        )
        return "{b.house_population} {loc(127, 20)} ( {note} )"
    }

    function health_note(b : Building) : string {
        let frog_days = b.house.frog_infest_days
        return (
            frog_days > 0 ? "{loc(127, 109)} {(frog_days + 15) / 16} {loc(8, 5)}"
            : b.has_plague ? "{loc(127, 107)} {b.disease_days} {loc(8, 44)}"
            : b.house_population > 0 && house_model(b.house_level).food_types.get() == 0 ? loc(127, 33)
            : ""
        )
    }
}

function happiness_text(happiness : int) : int {
    return happiness >= 50 ? 26 : happiness >= 1 ? 31 - happiness / 10 : 32
}

[window(kind=building_info_window)]
struct InfoWindowVacantLot : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            check_fn = "is_shown"
            help_id = "message_housing_and_desirability"

            OuterPanel background { size = (29, 21) }

            Text title {
                pos = (0, 16)
                size = (px(28), px(1))
                text = "$\{128.0\}"
                font = Font.large_black_on_light
                align = "center"
            }

            InnerPanel inner_panel {
                pos = (16, 40)
                size = (27, 13)
            }

            Text describe {
                pos = (36, 114)
                font = Font.normal_black_on_dark
                multiline = true
                wrap = px(25)
            }

            CloseButton button_close {}
            HelpButton button_help {}
        }
    }

    function is_shown() : bool {
        let b & = object_info().building
        return b.house != null && b.is_vacant_lot
    }

    function init(bid : int) {
        let tile = get_building(bid).tile
        w.describe.text = loc(128, map_road_within_radius(int2(tile.x, tile.y), 1, 2) ? 1 : 2)
    }
}
