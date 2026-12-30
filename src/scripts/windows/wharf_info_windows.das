module wharf_info_windows

require building_info_window

struct MilitaryWharfInfoWindow : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            first_advisor = Advisor.military

            OuterPanel background { size = (29, 16) }
        }
    }

    function init(bid : int) {
        let b & = get_building(bid)
        w.warning_text.text = b.has_road_access ? loc(b.meta_text_id, 1) : loc("#building_no_road_access")
        self.setup_advisors()
    }
}

[window(kind=building_info_window)]
struct TransportWharfInfoWindow : MilitaryWharfInfoWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui.add_related(BuildingType.transport_wharf)
    }
}

[window(kind=building_info_window)]
struct WarshipwharfInfoWindow : MilitaryWharfInfoWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui.add_related(BuildingType.warship_wharf)
    }
}
