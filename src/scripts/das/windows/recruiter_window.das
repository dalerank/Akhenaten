module recruiter_window

require building_info_window
require ../buildings/recruiter_orders.das
require ../figures/batalions.das

[window(kind=building_info_window)]
struct InfoWindowRecruiter : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            first_advisor = Advisor.military
            ui.add_related(BuildingType.recruiter)

            OuterPanel background { size = (29, 20) }

            Text warning_text {
                pos = (20, 46)
                text = "$\{text.1\}"
                wrap = px(27)
                font = Font.normal_black_on_light
                multiline = true
            }

            ResourceIcon icon_weapon {
                pos = (24, 100)
                resource = Resource.weapons
            }

            Text storage_state {
                pos = (46, 104)
                text = "$\{8.10\} $\{building.first_material_stored\}"
                font = Font.normal_black_on_light
                wrap = px(27)
                multiline = true
            }

            ResourceIcon icon_chariots {
                pos = (240, 100)
                resource = Resource.chariots
            }

            Text chariots_state {
                pos = (262, 104)
                font = Font.normal_black_on_light
            }

            Text progress_desc {
                pos = (32, 104)
                font = Font.normal_black_on_light
            }

            self.add_workers_panel(ui, int2(16, 125), int2(27, 5), workers_line(" "))

            Text priority_text {
                pos = (46, 210)
                font = Font.normal_black_on_light
                text = loc(50, 21)
            }

            self.add_priority(ui, "tower", 91, 228)
            self.add_priority(ui, "fort", 89, 248)
        }
    }

    function add_priority(var ui : WindowParams; name : string; group, y : int) {
        ui {
            Text "{name}_text" {
                pos = (74, y + 4)
                font = Font.normal_black_on_light
                text = loc(group, 0)
            }

            Button "{name}_button" {
                pos = (46, y)
                size = (20, 20)
                font = Font.normal_black_on_dark
                textfn = "{name}_mark"
                onclick_event = "set_{name}_priority"
            }
        }
    }

    function mark(priority : Priority) : string {
        return get_building(object_info().bid).recruiter_priority() == priority ? "x" : ""
    }

    function tower_mark() : string {
        return self.mark(Priority.towers)
    }

    function fort_mark() : string {
        return self.mark(Priority.forts)
    }

    function set_priority(priority : Priority) {
        emit(event_player_recruiter_set_priority(bid = object_info().bid, priority = int(priority)))
    }

    function on_set_tower_priority() {
        self.set_priority(Priority.towers)
    }

    function on_set_fort_priority() {
        self.set_priority(Priority.forts)
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        w.chariots_state.text = "{b.stored_resource(Resource.chariots)}"
        var note = loc(group, 1)
        if (!b.has_road_access) {
            note = "{note} {loc("#building_no_road_access")}"
        } elif (b.num_workers <= 0) {
            note = "{note} {loc(group, 3)}"
        } elif (!recruits_needed() && !has_tower_sentry_request()) {
            note = "{note} {loc(group, 4)}"
        } else {
            let armed = b.stored_resource(Resource.weapons) > 0 ? 4 : 0
            w.workers_text.text = loc(group, by_share(b.worker_percentage, fixed_array(8, 7, 6, 5)) + armed)
        }
        w.warning_text.text = note
        self.setup_advisors()
    }
}
