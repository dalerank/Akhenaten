module plaza

require building_base
require building_config

[building(type=plaza)]
struct Plaza : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 1
            cost = (3, 5, 10, 15, 20)
            fire_proof = true
            damage_proof = true
            info_sound = "Wavs/FANFARE1.wav"

            meta { text_id = 137; help_link = "message_building_garden_plaze_statue" }
            flags { is_beautification = true }
            desirability { value = 4; step = 1; step_size = -2; radius = 2 }
            planner_update_rule { is_draggable = true }

            animations {
                Anim preview { pack = Pack.general; id = 168 }
                Anim base { pack = Pack.general; id = 168 }
            }
        }
    }

    function pavable(tile : Tile) : bool {
        return (tile.has_terrain(TERRAIN_ROAD) && !tile.has_terrain(TERRAIN_WATER | TERRAIN_BUILDING | TERRAIN_CANAL)
            && tile.is_paved_road())
    }

    function pave(p : PlannerPreview) : int {
        let from = p.drag_start
        let to = p.tile
        var paved = 0
        restore_map_before_build(true)
        for (y in range(min(from.y, to.y), max(from.y, to.y) + 1)) {
            for (x in range(min(from.x, to.x), max(from.x, to.x) + 1)) {
                let tile = Tile(x, y)
                if (tile.inside() && self.pavable(tile)) {
                    paved += tile.is_plaza_or_earthquake() ? 0 : 1
                    tile.mark_plaza()
                }
            }
        }
        update_plaza_images()
        return paved
    }

    function construction_update(var p : PlannerPreview) {
        p.items = self.pave(p)
    }

    function construction_place(var p : PlannerPreview) {
        p.items = self.pave(p)
    }
}
