module religion_overlays

require house_access

[overlay(type=religion)]
struct ReligionOverlay : OverlayBase {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_menu_religion"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.priest))
        p.show_buildings(fixed_array(BuildingType.festival_square, BuildingType.temple_ra,
            BuildingType.temple_complex_ra, BuildingType.shrine_ra, BuildingType.temple_osiris,
            BuildingType.temple_complex_osiris, BuildingType.shrine_osiris, BuildingType.roadblock))
    }

    function building_tooltip() {
        let house = o.house
        let levels = fixed_array("none", "one", "two", "three", "four", "all", "shrine_and_all")
        let all = 5
        let gods = house != null ? min(house.num_gods, all + 1) : all + 1
        let key = "#religion_access_{levels[gods]}"
        let names = gods < all ? self.worshipped(house) : ""
        o.tooltip = empty(names) ? key : "{loc(key)}:\n{names}"
    }

    function worshipped(house : HouseData?) : string {
        let access = fixed_array(house.temple_osiris, house.temple_ra, house.temple_ptah, house.temple_seth,
            house.temple_bast)
        let gods = fixed_array(God.god_osiris, God.god_ra, God.god_ptah, God.god_seth, God.god_bast)
        var names = ""
        for (served, god in access, gods) {
            if (served > 0) {
                let name = loc(59, 11 + int(god))
                names = empty(names) ? name : "{names}, {name}"
            }
        }
        return names
    }

    function column_height() : int {
        let house = o.house
        return house != null && house.population > 0 && house.num_gods > 0 ? house.num_gods * 17 / 10 : COLUMN_NONE
    }
}

struct GodOverlay : HouseColumnOverlay {
    function god_config(var p : city_overlay_params; title : string; temple, complex, shrine : BuildingType) {
        p.title_text = title
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.priest))
        p.show_buildings(fixed_array(temple, complex, shrine, BuildingType.roadblock))
    }
}

[overlay(type=religion_osiris)]
struct OsirisOverlay : GodOverlay {
    function config(var p : city_overlay_params) {
        self.god_config(p, "#overlay_osiris", BuildingType.temple_osiris, BuildingType.temple_complex_osiris,
            BuildingType.shrine_osiris)
    }

    function access(house : HouseData?) : int {
        return house.temple_osiris
    }
}

[overlay(type=religion_ra)]
struct RaOverlay : GodOverlay {
    function config(var p : city_overlay_params) {
        self.god_config(p, "#overlay_ra", BuildingType.temple_ra, BuildingType.temple_complex_ra, BuildingType.shrine_ra)
    }

    function access(house : HouseData?) : int {
        return house.temple_ra
    }
}

[overlay(type=religion_ptah)]
struct PtahOverlay : GodOverlay {
    function config(var p : city_overlay_params) {
        self.god_config(p, "#overlay_ptah", BuildingType.temple_ptah, BuildingType.temple_complex_ptah,
            BuildingType.shrine_ptah)
    }

    function access(house : HouseData?) : int {
        return house.temple_ptah
    }
}

[overlay(type=religion_seth)]
struct SethOverlay : GodOverlay {
    function config(var p : city_overlay_params) {
        self.god_config(p, "#overlay_seth", BuildingType.temple_seth, BuildingType.temple_complex_seth,
            BuildingType.shrine_seth)
    }

    function access(house : HouseData?) : int {
        return house.temple_seth
    }
}

[overlay(type=religion_bast)]
struct BastOverlay : GodOverlay {
    function config(var p : city_overlay_params) {
        self.god_config(p, "#overlay_bast", BuildingType.temple_bast, BuildingType.temple_complex_bast,
            BuildingType.shrine_bast)
    }

    function access(house : HouseData?) : int {
        return house.temple_bast
    }
}
