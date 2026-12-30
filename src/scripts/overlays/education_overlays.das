module education_overlays

require house_access

[overlay(type=academy)]
struct AcademyOverlay : HouseAccessOverlay {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_academy"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.librarian))
        p.show_buildings(fixed_array(BuildingType.library, BuildingType.roadblock))
    }

    function service() : string {
        return "academy"
    }

    function access(house : HouseData?) : int {
        return house.academy
    }

    function column_height() : int {
        return self.served_column()
    }
}

[overlay(type=library)]
struct LibraryOverlay : HouseAccessOverlay {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_library"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.librarian))
        p.show_buildings(fixed_array(BuildingType.library, BuildingType.roadblock))
    }

    function service() : string {
        return "library"
    }

    function access(house : HouseData?) : int {
        return house.library
    }

    function column_height() : int {
        return self.served_column()
    }
}

[overlay(type=scribal_school)]
struct ScribalSchoolOverlay : HouseAccessOverlay {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_scribal_school"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.teacher))
        p.show_buildings(fixed_array(BuildingType.scribal_school, BuildingType.roadblock))
    }

    function service() : string {
        return "school"
    }

    function access(house : HouseData?) : int {
        return house.school
    }

    function column_height() : int {
        return self.populated_column() != COLUMN_NONE ? self.served_column() : COLUMN_NONE
    }
}

[overlay(type=education)]
struct EducationOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_education"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.scriber, FigureType.librarian, FigureType.teacher))
        p.show_buildings(fixed_array(BuildingType.scribal_school, BuildingType.library, BuildingType.academy,
            BuildingType.roadblock))
    }

    function building_tooltip() {
        let house = o.house
        if (house == null) {
            return
        }
        let levels = fixed_array("none", "school_or_library", "school_and_library", "academy_district")
        if (house.education < length(levels)) {
            o.tooltip = "#education_access_{levels[house.education]}"
        }
    }

    function column_height() : int {
        let house = o.house
        return house != null && house.education > 0 ? house.education * 3 - 1 : COLUMN_NONE
    }
}
