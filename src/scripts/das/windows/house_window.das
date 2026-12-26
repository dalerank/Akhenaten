module house_window

require building_info_window
require bazaar_window
require house_needs

[window(kind=building_info_window)]
struct InfoWindowHouse : BuildingInfoWindow {
    function config(var p : WindowParams) {
        p.check_fn = "is_shown"
        p.help_id = "message_housing_and_desirability"
        p.add("background", OuterPanel(size = int2(29, 23)))
        p.add("title", Text(pos = int2(0, 16), size = int2(px(28), px(1)), font = Font.large_black_on_light,
            align = "center"))
        p.add("evolve_reason", Text(pos = int2(32, 40), size = int2(px(27), -1), font = Font.normal_black_on_light,
            rich = true, wrap = px(27), scroll = false))
        add_stock_rows(p, 95, 100, 120, 124)
        p.add("tenants_panel", InnerPanel(pos = int2(16, 148), size = int2(27, 10)))
        p.add("people_icon", Image(pos = int2(34, 154), pack = Pack.general, id = 134, offset = 13))
        p.add("people_text", Text(pos = int2(64, 164), font = Font.normal_black_on_dark))
        p.add("tax_info", Text(pos = int2(36, 194), font = Font.normal_black_on_dark))
        for (id, y in fixed_array("happiness_info", "additional_info"), fixed_array(214, 234)) {
            p.add(id, Text(pos = int2(36, y), font = Font.normal_black_on_dark, multiline = true, wrap = px(27)))
        }
        p.add("button_close", CloseButton())
        p.add("button_help", HelpButton())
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
    function config(var p : WindowParams) {
        p.check_fn = "is_shown"
        p.help_id = "message_housing_and_desirability"
        p.add("background", OuterPanel(size = int2(29, 21)))
        p.add("title", Text(pos = int2(0, 16), text = "$\{128.0\}", size = int2(px(28), px(1)),
            font = Font.large_black_on_light, align = "center"))
        p.add("inner_panel", InnerPanel(pos = int2(16, 40), size = int2(27, 13)))
        p.add("describe", Text(pos = int2(36, 114), font = Font.normal_black_on_dark, multiline = true,
            wrap = px(25)))
        p.add("button_close", CloseButton())
        p.add("button_help", HelpButton())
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
