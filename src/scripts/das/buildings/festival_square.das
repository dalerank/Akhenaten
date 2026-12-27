module festival_square

require building_base
require building_config

[building(type=festival_square)]
struct FestivalSquare : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 5
            cost = (100, 250, 500, 1000, 1500)
            info_sound = "Wavs/prefecture.wav"
            fire_proof = true
            damage_proof = true

            meta { text_id = 188; help_link = "message_building_festival_square" }
            flags { no_map_edge_margin = true; is_religion = true }
            desirability { value = 16; step = 2; step_size = -3; radius = 5 }
            planner_update_rule { unique_building = true }

            animations {
                Anim base { pack = Pack.general; id = 49 }
                Anim square { pack = Pack.general; id = 49 }
            }
        }
    }

    function setup_preview_graphics(var p : PlannerPreview) {
        let size = building_params(BuildingType.festival_square).building_size
        p.init_tiles(size, size)
    }

    function ghost_preview(var p : PlannerPreview) {
        let size = building_params(BuildingType.festival_square).building_size
        let tiles = size * size
        if (venue_orientation(p.tile, VenueModeOrientation.festival_square) < 0) {
            p.draw_blocked(p.pixel, tiles)
            return
        }
        let square = building_params(BuildingType.festival_square).first_image("square")
        let placed = count_buildings(BuildingType.festival_square) > 0
        for (i in range(tiles)) {
            let col = i % size
            let row = i / size
            let pixel = p.pixel + int2((col - row) * 30, (col + row) * 15)
            if (placed) {
                p.draw_ground_blocked(pixel, square + i)
            } else {
                p.draw_ground(pixel, square + i)
            }
        }
    }
}
