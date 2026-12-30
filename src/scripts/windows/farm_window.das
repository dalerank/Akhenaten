module farm_window

require building_info_window
require floods_text
require ../buildings/crops.das

[window(kind=building_info_window)]
struct InfoWindowFarm : BuildingInfoWindow {
    function config(var ui : WindowParams) {
        ui {
            super.config(ui)

            for (farm in fixed_array(BuildingType.grain_farm, BuildingType.grain_meadow_farm, BuildingType.lettuce_farm,
                BuildingType.lettuce_meadow_farm, BuildingType.chickpeas_farm, BuildingType.chickpeas_meadow_farm,
                BuildingType.pomegranates_farm, BuildingType.pomegranates_meadow_farm, BuildingType.barley_farm,
                BuildingType.barley_meadow_farm, BuildingType.flax_farm, BuildingType.flax_meadow_farm,
                BuildingType.henna_farm, BuildingType.henna_meadow_farm, BuildingType.figs_farm,
                BuildingType.figs_meadow_farm)) {
                ui.add_related(farm)
            }

            OuterPanel background { size = (29, 19) }

            ResourceIcon resource {
                pos = (10, 10)
                prop = "$\{building.output_resource\}"
            }

            Text progress_desc {
                pos = (32, 40)
                font = Font.normal_black_on_light
            }

            self.add_note(ui, "labor_status", 66, 26)

            Text flood_info {
                pos = (32, 186)
                font = Font.normal_black_on_light
            }

            self.add_note(ui, "farm_state", 206, 27)
            self.add_note(ui, "farm_desc", 226, 26)
            self.add_note(ui, "basin_info", 246, 26)
        }
    }

    function add_note(var ui : WindowParams; id : string; y, width : int) {
        ui {
            Text "{id}" {
                pos = (32, y)
                font = Font.normal_black_on_light
                wrap = px(width)
                multiline = true
            }
        }
    }

    function labor_note(b : Building) : string {
        let group = b.meta_text_id
        return (
            b.num_workers <= 0 ? loc(group, 5)
            : !b.has_road_access ? loc("#building_no_road_access")
            : resource_is_mothballed(b.output_resource) ? loc(group, 4)
            : int(b.curse_days_left) > 4 ? loc(group, 11)
            : loc(group, by_share(b.worker_percentage, fixed_array(10, 9, 8, 7, 6)))
        )
    }

    function init(bid : int) {
        let b & = get_building(bid)
        let group = b.meta_text_id
        let floodplain = (b.tile.terrain() & TERRAIN_FLOODPLAIN) != 0
        w.warning_text.text = ""
        w.labor_status.text = self.labor_note(b)
        w.workers_desc.text = b.num_workers <= 0 && floodplain ? loc(177, 5) : ""
        w.progress_desc.text = (
            "{loc(group, 2)} {building_farm_progress_pct(bid)}% {loc(group, 3)} "
            + "{loc(group, 12)} {building_farm_fertility(bid)}% {loc(group, 13)}"
        )
        w.farm_desc.text = loc(group, 1)
        w.farm_state.text = loc(177, building_farm_is_irrigated(bid) ? 0 : 1)
        if (floodplain) {
            w.flood_info.text = city().floods_water_high ? "" : "{loc(177, 2)} {flood_month_name()}"
        } else {
            w.flood_info.text = "{loc(group, 14)} {loc(160, crop_of(b).next_harvest(city().month, game_day()))}"
        }
        let in_basin = floodplain && game_feature("gameplay_enhanced_flood_basins") && b.tile.in_sealed_basin()
        w.basin_info.text = in_basin ? loc("#farm_in_flood_basin") : ""
    }
}
