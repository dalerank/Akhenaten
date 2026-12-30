module education_window

require building_info_window

struct PapyrusSchoolWindow : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)

            ResourceIcon resource_icon { pos = (32, 100) }

            Text resource_stored {
                pos = (60, 100)
                size = (px(27), 20)
                font = Font.normal_black_on_light
            }

            InnerPanel inner_panel {
                pos = (16, 120)
                size = (27, 5)
            }

            self.add_workers(ui, workers_line())
        }
    }
}

[window(kind=building_info_window)]
struct InfoWindowEducation : PapyrusSchoolWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            first_advisor = Advisor.education
            ui.add_related(BuildingType.academy)
            ui.add_related(BuildingType.library)

            Text workers_desc {
                pos = (66, 152)
                font = Font.normal_black_on_dark
                multiline = true
                wrap = px(24)
            }
        }
    }

    function init(bid : int) {
        log_marker("window_show:info_window_education")
        let b & = get_building(bid)
        let papyrus = b.stored_resource(Resource.papyrus)
        w.warning_text.text = "#library_info"
        w.resource_icon.resource = Resource.papyrus
        w.resource_stored.text = "{loc("#sheets_of_papyrus")} {papyrus}"
        w.workers_desc.text = (
            !b.has_road_access ? "#building_no_road_access"
            : b.num_workers <= 0 || papyrus <= 0 ? "#library_info_idle"
            : "#library_info_ok"
        )
        self.setup_advisors()
    }
}

[window(kind=building_info_window)]
struct ScribalSchoolInfoWindow : PapyrusSchoolWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)
            ui.add_related(BuildingType.scribal_school)

            Text workers_desc {
                parent = "inner_panel"
                pos = (50, 32)
                font = Font.normal_black_on_dark
                multiline = true
                wrap = px(24)
            }
        }
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        let papyrus = b.stored_resource(Resource.papyrus)
        w.warning_text.text = loc(group, 1)
        w.resource_icon.resource = Resource.papyrus
        w.resource_stored.text = "{loc(23, 77)} {papyrus}"
        w.workers_desc.text = (
            !b.has_road_access ? loc("#building_no_road_access")
            : loc(group, b.num_workers <= 0 || papyrus <= 0 ? 2 : 3)
        )
    }
}
