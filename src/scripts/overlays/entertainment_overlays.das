module entertainment_overlays

require house_access

[overlay(type=entertainment)]
struct EntertainmentOverlay : HouseColumnOverlay {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_entertainment"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.juggler, FigureType.musician, FigureType.dancer, FigureType.senet_player,
            FigureType.zookeeper, FigureType.charior_racer))
        p.show_buildings(fixed_array(BuildingType.juggler_school, BuildingType.booth, BuildingType.conservatory,
            BuildingType.bandstand, BuildingType.dance_school, BuildingType.pavillion, BuildingType.bullfight_school,
            BuildingType.senet_house, BuildingType.zoo, BuildingType.roadblock))
    }

    function access(house : HouseData?) : int {
        return house.entertainment
    }

    function building_tooltip() {
        let house = o.house
        let levels = fixed_array("none", "barely", "very_limited", "limited", "some", "several", "reasonable", "good",
            "very_good", "excellent", "max")
        var tier = length(levels) - 1
        if (house != null && house.entertainment < 90) {
            tier = house.entertainment > 0 ? house.entertainment / 10 + 1 : 0
        }
        o.tooltip = "#entertainment_access_{levels[tier]}"
    }
}

[overlay(type=booth)]
struct BoothOverlay : HouseAccessOverlay {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_booth"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.juggler))
        p.show_buildings(fixed_array(BuildingType.juggler_school, BuildingType.booth, BuildingType.roadblock))
    }

    function service() : string {
        return "booth"
    }

    function access(house : HouseData?) : int {
        return max(house.booth_juggler, house.bandstand_juggler)
    }

    function column_height() : int {
        return self.served_column()
    }
}

[overlay(type=bandstand)]
struct BandstandOverlay : HouseColumnOverlay {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_bandstand"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.musician, FigureType.juggler))
        p.show_buildings(fixed_array(BuildingType.conservatory, BuildingType.bandstand, BuildingType.roadblock))
    }

    function access(house : HouseData?) : int {
        return max(house.bandstand_musician, house.pavillion_musician)
    }

    function show_figure() : bool {
        let f = o.figure
        let performer = f.figure_type == FigureType.musician || f.figure_type == FigureType.juggler
        return f.valid && performer && f.is_going_to(BuildingType.bandstand)
    }

    function building_tooltip() {
        let house = o.house
        if (house == null) {
            return
        }
        let value = self.access(house)
        let level = value <= 20 ? "none" : value <= 40 ? "low" : value <= 80 ? "medium" : "high"
        o.tooltip = "#bandstand_{level}"
    }
}

[overlay(type=pavilion)]
struct PavilionOverlay : HouseAccessOverlay {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_pavilion"
        p.columns(ColumnType.positive)
        p.show_buildings(fixed_array(BuildingType.conservatory, BuildingType.dance_school, BuildingType.pavillion,
            BuildingType.roadblock))
    }

    function service() : string {
        return "pavilion"
    }

    function access(house : HouseData?) : int {
        return house.pavillion_dancer
    }

    function show_figure() : bool {
        let f = o.figure
        let musician = f.figure_type == FigureType.musician && f.is_going_to(BuildingType.pavillion)
        return f.valid && (f.figure_type == FigureType.dancer || musician)
    }
}

[overlay(type=senet_house)]
struct SenetHouseOverlay : HouseAccessOverlay {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_senet_house"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.senet_player))
        p.show_buildings(fixed_array(BuildingType.bullfight_school, BuildingType.senet_house, BuildingType.roadblock))
    }

    function service() : string {
        return "senet"
    }

    function access(house : HouseData?) : int {
        return house.senet_player
    }
}

[overlay(type=zoo)]
struct ZooOverlay : HouseAccessOverlay {
    function config(var p : city_overlay_params) {
        p.title_text = "#overlay_zoo"
        p.columns(ColumnType.positive)
        p.show_walkers(fixed_array(FigureType.zookeeper))
        p.show_buildings(fixed_array(BuildingType.zoo, BuildingType.roadblock))
    }

    function service() : string {
        return "zoo"
    }

    function access(house : HouseData?) : int {
        return house.zookeeper
    }
}

function private is_going_to(f : Figure?; venue : BuildingType) : bool {
    let destination = f.destination_building
    return destination != null && destination.valid && destination.building_type == venue
}
