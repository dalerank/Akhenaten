module risk_overlays

require overlay_base

[overlay(type=fire)]
struct FireOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_fire"
        p.columns(ColumnType.risk)
        p.show_walkers(fixed_array(FigureType.fireman))
        p.show_buildings(fixed_array(BuildingType.firehouse, BuildingType.burning_ruin, BuildingType.festival_square,
            BuildingType.roadblock))
    }

    function is_highlighted() : bool {
        let b = o.building
        return b.placed && b.is_one_of(fixed_array(BuildingType.firehouse, BuildingType.burning_ruin,
            BuildingType.festival_square, BuildingType.roadblock))
    }

    function risk_percentage() : int {
        return o.building.placed ? calc_percentage(int(o.building.fire_risk), 1000) : 0
    }

    function building_tooltip() {
        let b = o.building
        if (!b.valid) {
            return
        }
        if (b.building_type == BuildingType.firehouse) {
            o.add_row("This month:", "{int(b.buildings_served_this_month)}")
            o.add_row("This year:", "{int(b.buildings_served_this_year)}")
            o.add_row("Total served:", "{int(b.total_buildings_served)}")
            o.add_row("Months active:", "{int(b.months_active)}")
            return
        }
        let risk = int(b.main.fire_risk)
        let level = (risk <= 0 ? "none" : risk <= 200 ? "negligible" : risk <= 400 ? "low" : risk <= 600 ? "some"
            : risk <= 800 ? "high" : "critical")
        o.tooltip = "#fire_risk_{level}"
    }

    function column_height() : int {
        let b = o.building
        if (game_feature.gameui_overlay_show_gray_buildings || !b.valid) {
            return COLUMN_NONE
        }
        if (b.prev_part_building_id != uint16(0) || b.fire_proof) {
            return COLUMN_NONE
        }
        let house = o.house
        let never_burns = fixed_array(BuildingType.gardens, BuildingType.bandstand, BuildingType.booth)
        if ((house != null && house.population <= 0) || b.is_one_of(never_burns)) {
            return COLUMN_NONE
        }
        return int(b.fire_risk) / 100
    }

    function show_building() : bool {
        return self.is_highlighted() || self.risk_percentage() > 10
    }

    function building_mask() : uint {
        return self.is_highlighted() ? COLOR_MASK_NONE : color_from_green_to_red(self.risk_percentage())
    }
}

[overlay(type=damage)]
struct DamageOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_damage"
        p.columns(ColumnType.risk)
        p.show_walkers(fixed_array(FigureType.architect))
        p.show_buildings(fixed_array(BuildingType.architect_post, BuildingType.festival_square, BuildingType.roadblock))
    }

    function building_tooltip() {
        if (!o.building.valid) {
            return
        }
        let risk = int(o.building.collapse_risk)
        let level = (risk <= 0 ? "perfect" : risk <= 40 ? "negligible" : risk <= 80 ? "low" : risk <= 120 ? "some"
            : risk <= 160 ? "many" : "critical")
        o.tooltip = "#damage_risk_{level}"
    }

    function column_height() : int {
        let b = o.building
        let risk = int(b.collapse_risk)
        return b.valid && b.prev_part_building_id == uint16(0) && risk > 0 ? risk / 100 : COLUMN_NONE
    }

    function draw_custom_top() {
        if (overlay_debug_text() && o.building.valid) {
            o.draw_debug_text("{int(o.building.collapse_risk)}", COLOR_LIGHT_BLUE)
        }
    }
}

[overlay(type=crime)]
struct CrimeOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_crime"
        p.columns(ColumnType.risk)
        p.show_walkers(fixed_array(FigureType.constable, FigureType.magistrate, FigureType.protester, FigureType.robber,
            FigureType.tomb_rober))
        p.show_buildings(fixed_array(BuildingType.police_station, BuildingType.festival_square, BuildingType.roadblock))
    }

    function tile_tooltip() {
        let level = o.tile.crime()
        o.tooltip = level < 0 ? "#crime_level_low" : level == 0 ? "#crime_level_normal" : "#crime_level_high"
    }

    function draw_custom_top() {
        if (overlay_debug_text()) {
            let value = o.building.valid ? o.building.crime_influence : o.tile.crime()
            o.draw_debug_text("{value}", COLOR_LIGHT_BLUE)
        }
    }
}

[overlay(type=criminal)]
struct CriminalOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_criminal"
        p.columns(ColumnType.water_access)
        p.show_buildings(fixed_array(BuildingType.roadblock))
    }

    function building_tooltip() {
        let house = o.house
        if (house != null && house.population > 0) {
            let value = house.crime_risk
            o.tooltip = (value >= 500 ? "#criminal_level_worst" : value >= 301 ? "#criminal_level_high"
                : value >= 201 ? "#criminal_level_secure" : value >= 101 ? "#crime_level_high"
                : value >= 1 ? "#crime_level_normal" : "#crime_level_low")
        }
    }
}

[overlay(type=problems)]
struct ProblemsOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_problems"
        p.columns(ColumnType.risk)
        p.show_walkers(fixed_array(FigureType.frog, FigureType.mummy, FigureType.locust))
        p.show_buildings(fixed_array(BuildingType.roadblock))
    }
}

[overlay(type=native)]
struct NativeOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_native"
        p.columns(ColumnType.risk)
        p.show_walkers(fixed_array(FigureType.indigenous_native))
        p.show_buildings(fixed_array(BuildingType.roadblock))
    }
}

[overlay(type=enemies)]
struct EnemiesOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.gray_buildings = false
    }

    function show_figure() : bool {
        return o.figure.overlay == Overlay.enemies
    }
}
