module venue

require building_base public
require building_config public

struct Venue : BuildingBase {
    function ghost_allow_tile(var p : PlannerPreview) {
        p.allow = p.allow || (p.tile.terrain() & TERRAIN_ROAD) != 0
    }

    function juggler_show() : int {
        var venue = b.entertainment()
        if (int(venue.juggler_visited) == 0) {
            return 0
        }
        venue.juggler_visited = uint8(int(venue.juggler_visited) - 1)
        return 1
    }

    function musician_show() : int {
        var venue = b.entertainment()
        if (int(venue.musician_visited) == 0) {
            return 0
        }
        venue.musician_visited = uint8(int(venue.musician_visited) - 1)
        return 1
    }
}
