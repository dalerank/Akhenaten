module health_overlays

require house_access

[overlay(type=apothecary)]
struct ApothecaryOverlay : HouseAccessOverlay {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_apothecary"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.herbalist))
        p.show_buildings(fixed_array(BuildingType.apothecary, BuildingType.roadblock))
    }

    function service() : string {
        return "apothecary"
    }

    function not_house_level() : string {
        return "medium"
    }

    function access(house : HouseData?) : int {
        return house.apothecary
    }
}

[overlay(type=dentist)]
struct DentistOverlay : HouseAccessOverlay {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_dentist"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.dentist))
        p.show_buildings(fixed_array(BuildingType.dentist, BuildingType.roadblock))
    }

    function service() : string {
        return "dentist"
    }

    function access(house : HouseData?) : int {
        return house.dentist
    }

    function column_height() : int {
        return self.served_column()
    }
}

[overlay(type=mortuary)]
struct MortuaryOverlay : HouseAccessOverlay {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_mortuary"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.embalmer))
        p.show_buildings(fixed_array(BuildingType.mortuary, BuildingType.roadblock))
    }

    function service() : string {
        return "mortuary"
    }

    function access(house : HouseData?) : int {
        return house.mortuary
    }

    function column_height() : int {
        return self.served_column()
    }
}

[overlay(type=physician)]
struct PhysicianOverlay : HouseAccessOverlay {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_physician"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.physician))
        p.show_buildings(fixed_array(BuildingType.physician, BuildingType.roadblock))
    }

    function service() : string {
        return "physician"
    }

    function not_house_level() : string {
        return "high"
    }

    function level(value : int) : string {
        return value <= 0 ? "none" : value <= 33 ? "low" : value <= 66 ? "medium" : "high"
    }

    function access(house : HouseData?) : int {
        return house.physician
    }
}

[overlay(type=health)]
struct HealthOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_health"
        p.columns(ColumnType.risk)
        p.show_walkers(fixed_array(FigureType.embalmer, FigureType.herbalist, FigureType.physician, FigureType.dentist))
        p.show_buildings(fixed_array(BuildingType.mortuary, BuildingType.apothecary, BuildingType.physician,
            BuildingType.dentist, BuildingType.roadblock))
    }

    function draw_custom_top() {
        if (!overlay_debug_text() || !o.building.valid) {
            return
        }
        let house = o.house
        let health = o.building.common_health
        o.draw_debug_text(house != null ? "{health}/{house.health}" : "{health}", COLOR_LIGHT_BLUE)
    }
}

[overlay(type=disease)]
struct DiseaseOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_disease"
        p.columns(ColumnType.risk)
        p.show_walkers(fixed_array(FigureType.physician, FigureType.plagued_citizen))
        p.show_buildings(fixed_array(BuildingType.physician, BuildingType.roadblock))
    }
}

[overlay(type=infected_housing)]
struct InfectedHousingOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_infected_housing"
        p.columns(ColumnType.risk)
        p.show_walkers(fixed_array(FigureType.physician, FigureType.herbalist))
        p.show_buildings(fixed_array(BuildingType.physician, BuildingType.apothecary, BuildingType.mortuary,
            BuildingType.roadblock))
    }

    function building_tooltip() {
        if (o.building.valid && o.building.is_sick()) {
            o.tooltip = "#health_diseased"
        }
    }

    function column_height() : int {
        let b = o.building
        return b.valid && b.prev_part_building_id == uint16(0) && b.is_sick() ? 10 : COLUMN_NONE
    }

    function show_building() : bool {
        let b = o.building
        let shown = fixed_array(BuildingType.physician, BuildingType.apothecary, BuildingType.mortuary,
            BuildingType.roadblock)
        return b.valid && (b.is_one_of(shown) || b.is_sick())
    }
}

[overlay(type=malaria)]
struct MalariaOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_malaria"
        p.columns(ColumnType.risk)
        p.show_walkers(fixed_array(FigureType.herbalist))
        p.show_buildings(fixed_array(BuildingType.apothecary, BuildingType.water_supply, BuildingType.roadblock))
    }

    function show_building() : bool {
        let b = o.building
        let shown = fixed_array(BuildingType.apothecary, BuildingType.water_supply, BuildingType.roadblock)
        return b.valid && (b.is_one_of(shown) || (b.is_sick() && b.malaria_risk > 0))
    }
}

[overlay(type=malaria_risk)]
struct MalariaRiskOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_malaria_risk"
        p.columns(ColumnType.risk)
        p.show_walkers(fixed_array(FigureType.herbalist))
        p.show_buildings(fixed_array(BuildingType.apothecary, BuildingType.water_supply, BuildingType.roadblock))
    }

    function building_tooltip() {
        if (!o.building.valid) {
            return
        }
        let risk = o.building.malaria_risk
        let level = (risk <= 0 ? "negligible" : risk <= 20 ? "some" : risk <= 40 ? "present" : risk <= 60 ? "imminent"
            : "critical")
        o.tooltip = "#malaria_risk_{level}"
    }

    function column_height() : int {
        let b = o.building
        let shown = b.valid && b.prev_part_building_id == uint16(0) && b.malaria_risk > 0
        return shown ? b.malaria_risk / 10 : COLUMN_NONE
    }

    function draw_custom_top() {
        if (!overlay_debug_text() || !o.building.valid) {
            return
        }
        let ground = o.tile.malaria_risk()
        let risk = o.building.malaria_risk
        if (ground <= 0 && risk <= 0) {
            return
        }
        let text = ground <= 0 ? "b:{risk}" : risk <= 0 ? "g:{ground}" : "g:{ground} b:{risk}"
        o.draw_debug_text(text, risk < 30 ? COLOR_LIGHT_GREEN : risk < 60 ? COLOR_YELLOW : COLOR_LIGHT_RED)
    }
}
