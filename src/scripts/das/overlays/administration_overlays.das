module administration_overlays

require house_access

[overlay(type=couthouse)]
struct CourthouseOverlay : HouseAccessOverlay {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_magistrate"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.magistrate))
        p.show_buildings(fixed_array(BuildingType.courthouse, BuildingType.roadblock))
    }

    function service() : string {
        return "magistrate"
    }

    function not_house_level() : string {
        return "high"
    }

    function level(value : int) : string {
        return value <= 0 ? "none" : value <= 33 ? "low" : value <= 66 ? "medium" : "high"
    }

    function access(house : HouseData?) : int {
        return house.magistrate
    }
}

[overlay(type=tax_income)]
struct TaxIncomeOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_tax_income"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.tax_collector))
        p.show_buildings(fixed_array(BuildingType.tax_collector, BuildingType.tax_collector_upgraded,
            BuildingType.village_palace, BuildingType.town_palace, BuildingType.city_palace,
            BuildingType.village_palace_up, BuildingType.town_palace_up, BuildingType.roadblock))
    }

    function building_tooltip() {
        let house = o.house
        let deben = house != null ? o.building.tax_income_deben : 0
        if (deben > 0) {
            let collected = loc("#tax_income_collected")
            o.tooltip = "{deben}{collected}"
        } else {
            let registered = house != null && house.tax_coverage > 0
            o.tooltip = registered ? "#tax_income_none_yet" : "#tax_income_not_registered"
        }
    }

    function column_height() : int {
        let house = o.house
        return house != null && house.population > 0 ? o.building.tax_income_deben / 25 : COLUMN_NONE
    }
}

[overlay(type=labor)]
struct LaborOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_labor"
        p.columns(ColumnType.risk)
        p.show_buildings(fixed_array(BuildingType.roadblock))
    }

    function show_figure() : bool {
        return o.figure.seeks_missing_labor()
    }

    function building_tooltip() {
        if (o.building.valid) {
            let percentage = o.building.worker_percentage
            let fifth = percentage <= 0 ? 0 : min((percentage + 19) / 20, 5)
            o.tooltip = loc(66, 52 + fifth)
        }
    }

    function column_height() : int {
        let b = o.building
        return b.valid && b.max_workers > 0 ? 10 - b.worker_percentage / 10 : COLUMN_NONE
    }

    function show_building() : bool {
        let b = o.building
        if (b.placed && b.building_type == BuildingType.work_camp) {
            return true
        }
        let understaffed = b.max_workers > 0 && b.num_workers <= 0
        return b.valid && (int(b.show_on_problem_overlay) != 0 || understaffed)
    }
}

[overlay(type=labor_access)]
struct LaborAccessOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_labor_access"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.labor_seeker))
        p.show_buildings(fixed_array(BuildingType.roadblock))
    }

    function needs_houses() : bool {
        let b = o.building
        return b.valid && o.house == null && int(b.params().min_houses_coverage) > 0
    }

    function coverage_percentage() : int {
        return calc_percentage(o.building.houses_covered, int(o.building.params().min_houses_coverage))
    }

    function show_figure() : bool {
        return o.figure.seeks_missing_labor()
    }

    function building_tooltip() {
        o.tooltip = "#labor_access_tooltip"
    }

    function column_height() : int {
        return self.needs_houses() ? clamp(self.coverage_percentage() / 10, 0, 10) : COLUMN_NONE
    }

    function show_building() : bool {
        return self.needs_houses() && self.coverage_percentage() < 50
    }
}

[overlay(type=empty_housing)]
struct EmptyHousingOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_empty_housing"
        p.columns(ColumnType.positive)
        p.show_buildings(fixed_array(BuildingType.roadblock))
    }

    function is_empty_house() : bool {
        let house = o.house
        return house != null && (o.building.is_vacant_lot || house.population <= 0)
    }

    function building_tooltip() {
        if (self.is_empty_house()) {
            o.tooltip = "#empty_housing_vacant"
        }
    }

    function show_building() : bool {
        let b = o.building
        return b.valid && (b.building_type == BuildingType.roadblock || self.is_empty_house())
    }
}

[overlay(type=water_crossings)]
struct WaterCrossingsOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_water_crossings"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.ferry_boat))
        p.show_buildings(fixed_array(BuildingType.ferry, BuildingType.roadblock))
    }

    function show_building() : bool {
        return o.building.valid && o.building.is_one_of(fixed_array(BuildingType.ferry, BuildingType.roadblock))
    }

    function building_tooltip() {
        if (o.building.valid && o.building.building_type == BuildingType.ferry) {
            o.tooltip = "#overlay_water_crossings_ferry"
        }
    }

    function tile_tooltip() {
        if (o.tile.is_bridge()) {
            o.tooltip = "#overlay_water_crossings_bridge"
        }
    }
}

let defense_types = fixed_array(
    BuildingType.mud_wall, BuildingType.brick_wall, BuildingType.wall,
    BuildingType.mud_tower, BuildingType.brick_tower, BuildingType.tower,
    BuildingType.mud_gatehouse, BuildingType.brick_gatehouse, BuildingType.gatehouse,
    BuildingType.mud_gatehouse_up, BuildingType.brick_gatehouse_up,
    BuildingType.decorative_gatehouse, BuildingType.tower_gatehouse)

[overlay(type=city_defenses)]
struct CityDefensesOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_city_defenses"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.tower_sentry, FigureType.constable))
        p.show_buildings(fixed_array(BuildingType.roadblock))
    }

    function show_building() : bool {
        let b = o.building
        return b.valid && (b.building_type == BuildingType.roadblock || b.is_one_of(defense_types))
    }

    function building_tooltip() {
        if (o.building.valid && o.building.is_one_of(defense_types)) {
            o.tooltip = "#overlay_city_defenses_structure"
        }
    }
}

[overlay(type=routing)]
struct RoutingOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_routing"
        p.columns(ColumnType.risk)
        p.show_buildings(fixed_array(BuildingType.roadblock))
    }
}

[overlay(type=architect_reach)]
struct ArchitectReachOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_architect_reach"
        p.columns(ColumnType.risk)
        p.show_walkers(fixed_array(FigureType.architect))
        p.show_buildings(fixed_array(BuildingType.architect_post, BuildingType.roadblock))
    }
}

function private seeks_missing_labor(f : Figure?) : bool {
    let home = f.home_building
    return (f.valid && f.figure_type == FigureType.labor_seeker && home != null
        && int(home.show_on_problem_overlay) != 0)
}
