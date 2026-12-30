module ferry_info_window

require building_info_window

[window(kind=building_info_window)]
struct InfoWindowFerry : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.ferry)

            OuterPanel background { size = (29, 18) }

            self.add_workers_panel(ui, int2(16, 140), int2(27, 5), employees_line())
        }
    }

    function problem(b : Building) : int {
        let partner_id = ferry_partner_id(int(b.id))
        if (partner_id == 0) {
            return 1
        }
        let partner & = get_building(partner_id)
        return (
            !b.has_road_access || !partner.has_road_access ? 2
            : b.num_workers <= 0 || partner.num_workers <= 0 ? 3
            : 0
        )
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let note = self.problem(b)
        w.warning_text.text = note > 0 ? loc(b.meta_text_id, note) : loc("#ferry_landing_ok")
        self.setup_advisors()
    }
}
