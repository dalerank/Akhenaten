module akh_test_well

require building_info_window
require well_info_window

[window(kind=building_info_window, name="well_info_window")]
struct AkhTestWell : WellInfoWindow {
    function config(var ui : WindowParams) {
        super.config(ui)
        ui {
            Text title {
                pos = (0, 12)
                font = Font.large_black_on_light
                text = "mod_b"
            }
        }
    }
}
