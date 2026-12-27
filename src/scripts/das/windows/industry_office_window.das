module industry_office_window

require building_info_window
require game/city/industry_management

[window(kind=building_info_window)]
struct IndustryOfficeInfoWindow : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.industry_office)

            OuterPanel background { size = (29, 18) }

            self.add_workers_panel(ui, int2(16, 145), int2(27, 5), workers_line())

            ResourceIcon resource_icon { pos = (32, 100) }

            Text resource_stored {
                pos = (60, 100)
                size = (px(27), 20)
                font = Font.normal_black_on_light
            }

            Text managed_text {
                pos = (32, 120)
                size = (px(27), 20)
                font = Font.normal_black_on_light
            }

            Button mothball_all {
                pos = (32, 230)
                size = (px(12), 25)
                text = "#industry_office_mothball_all"
            }

            Button unmothball_all {
                pos = (px(15), 230)
                size = (px(12), 25)
                text = "#industry_office_unmothball_all"
            }
        }
    }

    function mothball_industry(mothball : bool) {
        let bid = object_info().bid
        if (industry_office_is_active(bid)) {
            emit(event_player_industry_office_mothball_all(bid = bid, mothball = mothball))
        }
    }

    function on_mothball_all() {
        self.mothball_industry(true)
    }

    function on_unmothball_all() {
        self.mothball_industry(false)
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let papyrus = b.stored_resource(Resource.papyrus)
        let active = industry_office_is_active(bid)
        let idle_note = (
            papyrus <= 0 ? "#industry_office_needs_papyrus"
            : b.num_workers <= 0 ? "#industry_office_needs_workers"
            : "#industry_office_inactive"
        )
        w.warning_text.text = loc("#building_industry_office_info")
        w.resource_icon.resource = Resource.papyrus
        w.resource_stored.text = "{loc(23, 77)} {papyrus}"
        w.managed_text.text = (
            active ? "{loc("#industry_office_managing")} {managed_industry_count(bid)}" : loc(idle_note)
        )
        w.mothball_all.enabled = active
        w.unmothball_all.enabled = active
        w.workers_desc.text = loc(
            !b.has_road_access ? "#building_no_road_access"
            : active ? "#industry_office_working"
            : idle_note
        )
    }
}
