module waterside

require building_base public
require building_config public

struct Waterside : BuildingBase {
    function waterside_config(var p : building_static_params) {
        with (p) {
            planner_update_rule.relative_orientation = 1
            needs.water_access = true
            needs.shoreline = true
            flags.no_map_edge_margin = true
        }
    }

    function highlight_access_tiles() {
        b.water_access_tile(0).highlight(HighlightMode.green)
        b.water_access_tile(1).highlight(HighlightMode.green)
    }

    function highlight_waypoints() {
        b.base_highlight_waypoints()
        self.highlight_access_tiles()
    }
}

struct Pier : Waterside {
    function side() : string {
        let turn = b.tile.image() - b.params().first_image("base")
        if (turn == 0) {
            return "n"
        }
        if (turn == 1) {
            return "w"
        }
        return turn == 2 ? "s" : "e"
    }

    function animate_mooring(moored : bool) {
        b.set_animation(!b.play_animation ? "none" : moored ? "work_{self.side()}" : "wait_{self.side()}")
    }
}
