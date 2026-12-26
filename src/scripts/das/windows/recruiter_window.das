module recruiter_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowRecruiter : BuildingInfoWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.first_advisor = Advisor.military
        p.add_related(BuildingType.recruiter)
        p.add("background", OuterPanel(size = int2(29, 20)))
        p.add("warning_text", Text(pos = int2(20, 46), text = "$\{text.1\}", wrap = px(27),
            font = Font.normal_black_on_light, multiline = true))
        p.add("icon_weapon", ResourceIcon(pos = int2(24, 100), resource = Resource.weapons))
        p.add("storage_state", Text(pos = int2(46, 104), text = "$\{8.10\} $\{building.first_material_stored\}",
            font = Font.normal_black_on_light, wrap = px(27), multiline = true))
        p.add("icon_chariots", ResourceIcon(pos = int2(240, 100), resource = Resource.chariots))
        p.add("chariots_state", Text(pos = int2(262, 104), font = Font.normal_black_on_light))
        p.add("progress_desc", Text(pos = int2(32, 104), font = Font.normal_black_on_light))
        self.add_workers_panel(p, int2(16, 125), int2(27, 5), workers_line(" "))
        p.add("priority_text", Text(pos = int2(46, 210), font = Font.normal_black_on_light, text = loc(50, 21)))
        self.add_priority(p, "tower", 91, 228)
        self.add_priority(p, "fort", 89, 248)
    }

    function add_priority(var p : WindowParams; name : string; group, y : int) {
        p.add("{name}_text", Text(pos = int2(74, y + 4), font = Font.normal_black_on_light, text = loc(group, 0)))
        p.add("{name}_button", Button(pos = int2(46, y), size = int2(20, 20), font = Font.normal_black_on_dark,
            textfn = "{name}_mark", onclick_event = "set_{name}_priority"))
    }

    function mark(priority : int) : string {
        return building_recruiter_get_priority(object_info().bid) == priority ? "x" : ""
    }

    function tower_mark() : string {
        return self.mark(0)
    }

    function fort_mark() : string {
        return self.mark(1)
    }

    function set_priority(priority : int) {
        emit(event_player_recruiter_set_priority(bid = object_info().bid, priority = priority))
    }

    function on_set_tower_priority() {
        self.set_priority(0)
    }

    function on_set_fort_priority() {
        self.set_priority(1)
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
        } elif (!formation_batalion_recruits_needed() && building_barracks_has_tower_sentry_request() == 0) {
            note = "{note} {loc(group, 4)}"
        } else {
            let armed = b.stored_resource(Resource.weapons) > 0 ? 4 : 0
            w.workers_text.text = loc(group, by_share(b.worker_percentage, fixed_array(8, 7, 6, 5)) + armed)
        }
        w.warning_text.text = note
        self.setup_advisors()
    }
}
