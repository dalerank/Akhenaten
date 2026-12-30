module well_info_window

require building_info_window

[window(kind=building_info_window)]
struct WellInfoWindow : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            ui.add_related(BuildingType.well)

            OuterPanel background { size = (29, 14) }

            Text title {
                pos = (0, 12)
                size = (px(28), 20)
                font = Font.large_black_on_light
                align = "center"
                text = "$\{loc.well_info_title\}"
            }

            Text text {
                pos = (32, 56)
                wrap = px(27)
                font = Font.normal_black_on_light
                multiline = true
            }
        }
    }

    function init(bid : int) {
        let status = map_water_supply_is_well_unnecessary(bid, 2)
        w.element("text").text = loc(
            status == WellStatus.unnecessary_fountain ? "#well_info_unneeded_fountain"
            : status == WellStatus.unnecessary_no_houses ? "#well_info_unneeded_no_houses"
            : "#well_info_necessary"
        )
    }
}
