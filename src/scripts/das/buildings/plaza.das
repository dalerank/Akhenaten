module plaza

require building_base
require building_config

[building(type=plaza)]
struct Plaza : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 168)
            animations.base = Anim(pack = Pack.general, id = 168)
            planner_update_rule.is_draggable = true
            fire_proof = true
            damage_proof = true
            meta.text_id = 137
            meta.help_link = "message_building_garden_plaze_statue"
            info_sound = "Wavs/FANFARE1.wav"
            building_size = 1
            cost.set(3, 5, 10, 15, 20)
            desirability.value.set(4)
            desirability.step.set(1)
            desirability.step_size.set(-2)
            desirability.radius.set(2)
            flags.is_beautification = true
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
