module water_trade_windows

require building_info_window

[window(kind=building_info_window)]
struct ShipyardInfoWindow : BuildingInfoWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.add_related(BuildingType.shipwright)
        p.add("background", OuterPanel(size = int2(29, 18)))
        p.add("warning_text", Text(pos = int2(28, 40), wrap = px(27), font = Font.normal_black_on_light,
            multiline = true))
        self.add_workers_panel(p, int2(16, 150), int2(27, 5), workers_line())
        p.add("ready_prod", Text(pos = int2(30, 110), size = int2(px(27), 20), font = Font.normal_black_on_light))
        p.add("resource_icon", ResourceIcon(pos = int2(32, 130), resource = Resource.timber))
        p.add("resource_stored", Text(pos = int2(60, 130), size = int2(px(27), 20),
            font = Font.normal_black_on_light))
    }

    function work_text(b : Building; timber : int) : int {
        let yard = b.shipyard
        if (yard == null) {
            return 4
        }
        if (yard.repairing) {
            return timber < 1 ? 10 : 6
        }
        if (yard.process_type == FigureType.none) {
            return 4
        }
        return timber == 0 && yard.process_type != FigureType.fishing_boat ? 9 : 5
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        let timber = b.stored_resource(Resource.timber)
        w.warning_text.text = loc(group, 1)
        w.resource_stored.text = "{loc(group, 7)} {timber}"
        w.ready_prod.text = "{loc(group, 2)} {calc_percentage(int(b.progress), 400)}% {loc(group, 3)}"
        w.workers_desc.text = (
            b.has_road_access ? loc(group, self.work_text(b, timber)) : loc("#building_no_road_access")
        )
    }
}

[window(kind=building_info_window)]
struct InfoWindowDock : BuildingInfoWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.add_related(BuildingType.dock)
        p.add_related(BuildingType.dock_up)
        p.add("background", OuterPanel(size = int2(29, 16)))
        p.add("orders", Button(margin = Margin(left = 100, bottom = -40), size = int2(270, 25), text = "$\{98.5\}",
            onclick_event = "open_orders_window"))
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        let orders = b.dock_accepts_any_goods ? "#dock_orders_hint" : "#dock_orders_closed"
        w.warning_text.text = "{loc(group, 1)}\n{loc(orders)}"
        let first = b.dock_has_trade_ship ? 2 : 6
        let staff = by_share(b.worker_percentage, fixed_array(first, first + 1, first + 2, first + 3))
        w.workers_desc.text = b.has_road_access ? loc(group, staff) : loc("#building_no_road_access")
    }

    function on_open_orders_window() {
        emit(event_show_window(id = "dock_orders_window"))
    }
}

[window(kind=building_info_window)]
struct InfoWindowFishingWharf : BuildingInfoWindow {
    function config(var p : WindowParams) {
        super.config(p)
        p.add_related(BuildingType.fishing_wharf)
        p.add("resource_img", ResourceIcon(pos = int2(32, 186), resource = Resource.fish))
        p.add("storage_desc", Text(pos = int2(62, 188), size = int2(px(27), 20), font = Font.normal_black_on_light))
    }

    function status(b : Building) : string {
        let group = b.meta_text_id
        if (!b.has_road_access) {
            return loc("#building_no_road_access")
        }
        if (resource_is_mothballed(Resource.fish)) {
            return loc(group, 9)
        }
        if (!b.has_figure(BuildingSlot.boat)) {
            return loc(group, 2)
        }
        let state = int(b.get_figure(BuildingSlot.boat).action_state)
        return loc(group, state >= 1 && state <= 5 ? state + 2 : 8)
    }

    function init(bid : int) {
        let b & = get_building(bid)
        w.warning_text.text = self.status(b)
        w.storage_desc.text = (
            game_feature("gameplay_change_fishing_boat_remake") ? "Stored fish {b.stored_resource(Resource.fish)}" : ""
        )
        self.setup_advisors()
    }
}
