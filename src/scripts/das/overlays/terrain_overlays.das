module terrain_overlays

require overlay_base

[overlay(type=water)]
struct WaterOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_menu_water"
        p.columns(ColumnType.water_access)
        p.show_walkers(fixed_array(FigureType.water_carrier))
        p.show_buildings(fixed_array(BuildingType.well, BuildingType.menu_beautification, BuildingType.water_lift,
            BuildingType.water_supply, BuildingType.roadblock))
    }
}

[overlay(type=desirability)]
struct DesirabilityOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_desirability"
        p.columns(ColumnType.water_access)
        p.show_buildings(fixed_array(BuildingType.roadblock))
    }

    function tile_tooltip() {
        let level = o.tile.desirability()
        o.tooltip = (level < 0 ? "#desirability_level_low" : level == 0 ? "#desirability_level_normal"
            : "#desirability_level_high")
    }
}

[overlay(type=fertility)]
struct FertilityOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_fertility"
        p.columns(ColumnType.positive)
        p.show_buildings(fixed_array(BuildingType.roadblock))
    }

    function building_tooltip() {
        if (o.building.valid && o.building.is_farm) {
            let value = o.building.tile.farm_fertility()
            o.tooltip = (value > 80 ? "#criminal_level_worst" : value > 60 ? "#criminal_level_high"
                : value > 40 ? "#criminal_level_secure" : value > 20 ? "#crime_level_high"
                : value > 10 ? "#crime_level_normal" : "#crime_level_low")
        }
    }
}

[overlay(type=irrigation)]
struct IrrigationOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_irrigation"
        p.columns(ColumnType.positive)
        p.show_buildings(fixed_array(BuildingType.water_lift, BuildingType.irrigation_ditch, BuildingType.roadblock))
    }

    function tile_tooltip() {
        let dry = (TERRAIN_TREE | TERRAIN_ROCK | TERRAIN_WATER | TERRAIN_ROAD | TERRAIN_ELEVATION | TERRAIN_ACCESS_RAMP
            | TERRAIN_RUBBLE | TERRAIN_WALL)
        if (o.tile.is_open_ground(dry)) {
            return
        }
        let value = o.tile.irrigation()
        o.tooltip = (value <= 0 ? "#irrigation_none" : value < 30 ? "#irrigation_low" : value < 60 ? "#irrigation_medium"
            : "#irrigation_high")
    }
}

[overlay(type=hide_cliffs)]
struct HideCliffsOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_hide_cliffs"
        p.columns(ColumnType.positive)
    }

    function tile_tooltip() {
        if (o.tile.is_open_ground(TERRAIN_ELEVATION | TERRAIN_ACCESS_RAMP)) {
            o.tooltip = "#overlay_hide_cliffs_hint"
        }
    }
}

[overlay(type=flood_basin)]
struct FloodBasinOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_flood_basin"
        p.columns(ColumnType.positive)
        p.show_buildings(fixed_array(BuildingType.dike, BuildingType.roadblock))
    }

    function tile_tooltip() {
        if (!game_feature("gameplay_enhanced_flood_basins")) {
            o.tooltip = "#overlay_flood_basin_off"
            return
        }
        let terrain = o.tile.terrain()
        if ((terrain & TERRAIN_DIKE) != 0) {
            o.tooltip = o.tile.near_basin() ? "#terrain_dike_sealed" : "#terrain_dike_breached"
        } elif (o.tile.in_sealed_basin()) {
            o.tooltip = "#terrain_dike_sealed"
        } else {
            o.tooltip = (terrain & TERRAIN_FLOODPLAIN) != 0 ? "#overlay_flood_basin_open" : "#overlay_flood_basin_none"
        }
    }
}

function private is_open_ground(tile : Tile; terrain : int) : bool {
    return (tile.terrain() & terrain) != 0 && (tile.terrain() & TERRAIN_BUILDING) == 0
}
