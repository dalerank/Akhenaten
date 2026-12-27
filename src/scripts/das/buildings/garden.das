module garden

require building_base
require building_config

[config_table]
function garden_looks(var looks : garden_looks_t) {
    looks {
        variants1 {
            Anim _1 { pack = Pack.general; id = 59 }
            Anim _2 { pack = Pack.general; id = 59; offset = 1 }
            Anim _3 { pack = Pack.general; id = 59; offset = 2 }
            Anim _4 { pack = Pack.general; id = 59; offset = 3 }
        }
        variants2 {
            Anim _1 { pack = Pack.general; id = 59; offset = 4 }
            Anim _2 { pack = Pack.general; id = 59; offset = 5 }
            Anim _3 { pack = Pack.general; id = 59; offset = 6 }
        }
        variants3 {
            Anim _1 { pack = Pack.general; id = 59; offset = 7 }
        }
    }
}

[building(type=gardens)]
struct Garden : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 1
            cost = (3, 5, 10, 15, 20)
            fire_proof = true
            damage_proof = true
            info_sound = "Wavs/park1.wav"
            city_sound = "garden"

            meta { text_id = 79; help_link = "message_building_garden_plaze_statue" }
            flags { is_beautification = true; no_road_access = true }
            desirability { value = 3; step = 1; step_size = -1; radius = 3 }
            planner_update_rule { is_draggable = true }

            animations {
                Anim preview { pack = Pack.general; id = 59 }
                Anim base { pack = Pack.general; id = 59 }
            }
        }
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
