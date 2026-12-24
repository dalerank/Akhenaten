module garden

require building_base
require building_config

[building(type=gardens)]
struct Garden : BuildingBase {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 59)
            animations.base = Anim(pack = Pack.general, id = 59)
            planner_update_rule.is_draggable = true
            fire_proof = true
            damage_proof = true
            meta.text_id = 79
            meta.help_link = "message_building_garden_plaze_statue"
            info_sound = "Wavs/park1.wav"
            city_sound = "garden"
            building_size = 1
            cost.set(3, 5, 10, 15, 20)
            desirability.value.set(3)
            desirability.step.set(1)
            desirability.step_size.set(-1)
            desirability.radius.set(3)
            flags.is_beautification = true
            flags.no_road_access = true
        }
        for (i in range(4)) {
            fill(p.garden_variants(1).add("_{i + 1}"), Anim(pack = Pack.general, id = 59, offset = i))
        }
        for (i in range(3)) {
            fill(p.garden_variants(2).add("_{i + 1}"), Anim(pack = Pack.general, id = 59, offset = 4 + i))
        }
        fill(p.garden_variants(3).add("_1"), Anim(pack = Pack.general, id = 59, offset = 7))
    }

    function plant(p : PlannerPreview; terrain : int) : int {
        let from = p.drag_start
        let to = p.tile
        var planted = 0
        for (y in range(min(from.y, to.y), max(from.y, to.y) + 1)) {
            for (x in range(min(from.x, to.x), max(from.x, to.x) + 1)) {
                let tile = Tile(x, y)
                if (tile.inside() && tile.can_place_garden() && !herd_point_in_area(tile, tile)) {
                    tile.add_terrain(terrain)
                    planted++
                }
            }
        }
        update_garden_images()
        return planted
    }

    function construction_update(var p : PlannerPreview) {
        restore_map_before_build(true)
        p.items = self.plant(p, TERRAIN_GARDEN | TERRAIN_PLANER_FUTURE)
    }

    function construction_place(var p : PlannerPreview) {
        p.update_land_routing()
        restore_map_before_build(true)
        if (herd_point_in_area(p.drag_start, p.tile)) {
            clear_construction_marks()
            show_construction_warning("#cannot_build_over_animal_breeding_grounds")
            return
        }
        p.items = self.plant(p, TERRAIN_GARDEN)
    }
}
