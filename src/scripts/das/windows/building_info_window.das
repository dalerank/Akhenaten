module building_info_window

require info_window public
require advisors public

struct BuildingInfoWindow : InfoWindow {
    function config(var p : WindowParams) {
        p.add("background", OuterPanel(size = int2(29, 17)))
        p.add("title", Text(pos = int2(0, 16), text = "$\{building.name\}", size = int2(px(29), 20),
            font = Font.large_black_on_light, align = "center"))
        p.add("warning_text", Text(pos = int2(20, 46), wrap = px(27), font = Font.normal_black_on_light,
            multiline = true))
        self.add_workers_panel(p, int2(16, 100), int2(27, 5), employees_line())
        p.add("first_advisor", ImageButton(margin = Margin(left = 40, bottom = -40), size = int2(28, 28),
            pack = Pack.general, id = 106, param1 = 0, onclick_event = "show_advisor", enabled = false))
        p.add("second_advisor", ImageButton(margin = Margin(left = 65, bottom = -40), size = int2(28, 28),
            pack = Pack.general, id = 106, param1 = 1, onclick_event = "show_advisor", enabled = false))
        p.add("third_advisor", ImageButton(margin = Margin(left = 96, bottom = -40), size = int2(28, 28),
            pack = Pack.general, id = 106, param1 = 2, onclick_event = "show_advisor", enabled = false))
        p.add("show_overlay", Button(margin = Margin(right = -64, bottom = -40), size = int2(23, 23),
            textfn = "overlay_text"))
        p.add("mothball", Button(margin = Margin(right = -90, bottom = -40), size = int2(23, 23),
            textfn = "mothball_text"))
        p.add("button_help", HelpButton())
        p.add("button_close", CloseButton())
    }

    function add_workers(var p : WindowParams; line : string = employees_line()) {
        p.add("workers_img", Image(parent = "inner_panel", pack = Pack.general, id = 134, offset = 14,
            pos = int2(20, 10)))
        p.add("workers_text", Text(parent = "inner_panel", pos = int2(50, 16), font = Font.normal_black_on_dark,
            text = line))
    }

    function add_workers_panel(var p : WindowParams; pos, size : int2; line : string) {
        p.add("inner_panel", InnerPanel(pos = pos, size = size))
        self.add_workers(p, line)
        p.add("workers_desc", Text(parent = "inner_panel", pos = int2(50, 32), font = Font.normal_black_on_dark,
            multiline = true, wrap = px(24)))
    }

    function init(bid : int) {
        self.setup_advisors()
    }

    function mothball_text() : string {
        return object_info().building.state == BuildingState.valid ? "x" : ""
    }

    function overlay_text() : string {
        return city_get_current_overlay() == object_info().building.overlay ? "V" : "v"
    }

    function on_show_overlay() {
        let overlay = object_info().building.overlay
        city_set_current_overlay(city_get_current_overlay() == overlay ? Overlay.none : overlay)
    }

    function on_mothball() {
        emit(event_player_building_mothball_toggle(bid = object_info().bid))
    }

    function advisor_at(slot : int) : Advisor {
        let info & = object_info()
        return (slot == 0 ? info.go_to_advisor_first
            : slot == 1 ? info.go_to_advisor_left_a
            : info.go_to_advisor_left_b)
    }

    function on_show_advisor(param1 : int) {
        show_advisor(self.advisor_at(param1))
    }

    function setup_advisors() {
        for (id, slot in fixed_array("first_advisor", "second_advisor", "third_advisor"), 0..3) {
            if (!w.has(id)) {
                continue
            }
            let advisor = self.advisor_at(slot)
            let show = advisor_available(advisor)
            w.element(id).enabled = show
            if (show) {
                w.element(id).image = advisor_portrait(advisor)
            }
        }
    }
}

function add_plain_description(var p : WindowParams; title, description : string) {
    p.add("background", OuterPanel(size = int2(29, 14)))
    p.add("title", Text(pos = int2(0, 12), size = int2(px(29), 13), text = title,
        font = Font.large_black_on_light, align = "center"))
    p.add("describe", Text(pos = int2(32, 56), wrap = px(27), text = description,
        font = Font.normal_black_on_light, multiline = true))
    p.add("button_help", HelpButton())
    p.add("button_close", CloseButton())
}

[window(kind=ui_window, name=building_info_window)]
struct CommonBuildingWindow : BuildingInfoWindow {
}

function workers_line(space : string = "") : string {
    return "$\{building.num_workers\} $\{8.12\} ({space}$\{model.laborers\} $\{69.0\}"
}

function employees_line(gap : string = "  ") : string {
    let needed = "$\{model.laborers\}{gap}$\{loc.building_employee_needed\}"
    return "$\{building.num_workers\} $\{loc.building_employee\} ( {needed} )"
}

function employment_note(b : Building) : string {
    let covered = int(b.houses_covered)
    if (b.num_workers >= int(b.max_workers)) {
        return covered < 40 ? loc("#building_poor_worker_access") : ""
    }
    return loc(
        city_population() <= 0 ? "#building_no_people_in_city"
        : covered <= 0 ? "#building_no_workers_nearby"
        : covered < 40 ? "#building_poor_worker_access"
        : "#building_labor_could_shift"
    )
}

function walker_state(b : Building) : string {
    if (!b.has_road_access) {
        return loc("#building_no_road_access")
    }
    let group = b.meta_text_id
    if (b.num_workers <= 0) {
        return loc(group, 9)
    }
    let staff = by_share(b.worker_percentage, fixed_array(8, 7, 6, 5, 4))
    return "{loc(group, b.has_figure(BuildingSlot.service) ? 2 : 3)} {loc(group, staff)}"
}
