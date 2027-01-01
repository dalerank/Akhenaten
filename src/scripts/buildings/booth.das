module booth

require venue

struct Config {
    size : int = 2
    booth_offsets : int2[4] = fixed_array(int2(0, 0), int2(30, 15), int2(0, 30), int2(-30, 15))
    booth_corners : int2[4] = fixed_array(int2(0, 0), int2(1, 0), int2(1, 1), int2(0, 1))
}

let settings = Config()

[building(type=booth)]
struct Booth : Venue {
    function config(var p : building_static_params) {
        p {
            building_size = settings.size
            cost = (10, 20, 40, 80, 150)
            laborers = 8
            fire_risk = 4
            damage_risk = 2
            city_sound = "booth"
            min_houses_coverage = 100
            labor_category = LaborCategory.entertainment
            info_sound = "Wavs/juggler_r.wav"

            meta { text_id = 72; help_link = "message_building_booth" }
            flags { no_map_edge_margin = true; is_entertainment = true; keeps_visitor_paths = true }
            desirability { value = 2; step = 1; step_size = -1; radius = 2 }

            animations {
                Anim booth { pack = Pack.general; id = 114 }
                Anim square { pack = Pack.general; id = 112 }
                Anim juggler {
                    pos = (35, 17)
                    pack = Pack.spr_ambient
                    id = 7
                    offset = -1
                    max_frames = 26
                    duration = 2
                }
            }
        }
    }

    function ghost_allow_tile(var p : PlannerPreview) {
        allow_road(p)
    }

    function setup_preview_graphics(var p : PlannerPreview) {
        p.init_tiles(settings.size, settings.size)
    }

    function ghost_preview(var p : PlannerPreview) {
        let tiles = settings.size * settings.size
        let orientation = p.tile.venue_orientation(VenueModeOrientation.booth)
        if (orientation < 0) {
            p.draw_blocked(p.pixel, tiles)
            return
        }

        let square = building_params(BuildingType.booth).first_image("square")
        for (i in range(tiles)) {
            let col = i % settings.size
            let row = i / settings.size
            p.draw_ground(p.pixel + int2((col - row) * 30, (col + row) * 15 - 15), square + i)
        }
        p.draw_ghost(p.pixel + settings.booth_offsets[orientation / 2],
            building_params(BuildingType.booth).first_image("booth"))
    }

    function on_place_update_tiles(orientation, style : int) {
        b.orientation = b.tile.venue_map_orientation(VenueModeOrientation.booth) / 2
        place_plaza(*b)
        self.place_booth(settings.booth_corners[b.orientation])
    }

    function spawn_figure() {
        if (b.is_main) {
            self.send_performer(FigureType.juggler, int(b.entertainment().juggler_visited), BuildingSlot.juggler)
        }
    }

    function update_day() {
        b.base_update_day()
        var venue = b.entertainment()
        venue.num_shows = uint8(show_goes_on(venue.juggler_visited))
    }

    function update_month() {
        b.base_update_month()
        var venue = b.entertainment()
        venue.play_index = uint8(b.booth_play_roll())
    }
}
