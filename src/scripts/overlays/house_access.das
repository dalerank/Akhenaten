module house_access

require overlay_base public

struct HouseColumnOverlay : OverlayBase {
    function access(house : HouseData?) : int {
        return 0
    }

    function populated_column() : int {
        let house = o.house
        return house != null && house.population > 0 ? self.access(house) / 10 : COLUMN_NONE
    }

    function served_column() : int {
        let house = o.house
        let value = house != null ? self.access(house) : 0
        return value > 0 ? value / 10 : COLUMN_NONE
    }

    function column_height() : int {
        return self.populated_column()
    }
}

struct HouseAccessOverlay : HouseColumnOverlay {
    function service() : string {
        return ""
    }

    function not_house_level() : string {
        return "low"
    }

    function level(value : int) : string {
        return value <= 0 ? "none" : value < 20 ? "low" : value < 80 ? "medium" : "high"
    }

    function building_tooltip() {
        let house = o.house
        let access_level = house != null ? self.level(self.access(house)) : self.not_house_level()
        o.tooltip = "#{self.service()}_access_{access_level}"
    }
}
