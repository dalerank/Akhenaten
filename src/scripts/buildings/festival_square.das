module festival_square

require building_base
require building_data
require venue
require building_config

struct SquareData {
    corner : int
    num_shows : uint8
    juggler_visited : uint8
    musician_visited : uint8
    dancer_visited : uint8
}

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

    function on_place_update_tiles(orientation, style : int) {
        var square = b.data(type<SquareData>)
        square.corner = b.tile.grid_offset
        b.orientation = orientation
        if (b.tile.fits(b.size)) {
            place_plaza(*b)
        }
    }

    function update_day() {
        b.base_update_day()
        var square = b.data(type<SquareData>)
        square.num_shows = uint8(show_goes_on(square.juggler_visited) + show_goes_on(square.musician_visited)
            + show_goes_on(square.dancer_visited))
    }

    function on_undo() {
        claim_plaza(*b, tile_at_offset(b.data(type<SquareData>).corner))
    }

    function update_map_orientation(orientation : int) {
        if (b.is_main) {
            turn_plaza(*b, tile_at_offset(b.data(type<SquareData>).corner), true)
        }
    }
}
