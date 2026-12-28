module pavilion

require venue

struct Config {
    stage_size : int = 2
}

let settings = Config()

let layouts = fixed_array(
    VenueLayout(orientation = 0, garden = int2(1, 2), other_garden = int2(3, 2), booth = int2(0, 2),
        stage = int2(0, 0), stand = int2(3, 0), stand_end = int2(3, 1)),
    VenueLayout(orientation = 1, garden = int2(2, 2), other_garden = int2(0, 2), booth = int2(3, 2),
        stage = int2(2, 0), stand = int2(0, 0), stand_end = int2(0, 1)),
    VenueLayout(orientation = 2, garden = int2(3, 0), other_garden = int2(3, 3), booth = int2(3, 1),
        stage = int2(1, 0), stand = int2(1, 3), stand_end = int2(2, 3)),
    VenueLayout(orientation = 3, garden = int2(3, 3), other_garden = int2(1, 0), booth = int2(3, 2),
        stage = int2(1, 2), stand = int2(2, 0), stand_end = int2(3, 0)),
    VenueLayout(orientation = 4, garden = int2(3, 3), other_garden = int2(0, 3), booth = int2(2, 3),
        stage = int2(2, 1), stand = int2(0, 1), stand_end = int2(0, 2)),
    VenueLayout(orientation = 5, garden = int2(1, 3), other_garden = int2(3, 3), booth = int2(0, 3),
        stage = int2(0, 1), stand = int2(3, 1), stand_end = int2(3, 2)),
    VenueLayout(orientation = 6, garden = int2(2, 0), other_garden = int2(2, 2), booth = int2(2, 3),
        stage = int2(0, 2), stand = int2(1, 0), stand_end = int2(0, 0)),
    VenueLayout(orientation = 7, garden = int2(0, 3), other_garden = int2(2, 1), booth = int2(2, 0),
        stage = int2(0, 0), stand = int2(2, 3), stand_end = int2(1, 3))
)

[building(type=pavillion)]
struct Pavilion : Venue {
    function config(var p : building_static_params) {
        p {
            building_size = 4
            cost = (100, 200, 300, 500, 800)
            laborers = 20
            fire_risk = 4
            damage_risk = 4
            city_sound = "pavilion"
            min_houses_coverage = 100

            meta { text_id = 74; help_link = "message_building_pavilion" }
            flags { no_map_edge_margin = true; is_entertainment = true }
            desirability { value = 6; step = 1; step_size = -1; radius = 6 }

            animations {
                Anim base { pack = Pack.general; id = 48 }
                Anim square { pack = Pack.general; id = 50 }
                Anim stand_sn_s { pack = Pack.general; id = 92 }
                Anim stand_sn_n { pack = Pack.general; id = 92; offset = 1 }
                Anim stand_sn_e { pack = Pack.general; id = 92; offset = 2 }
                Anim juggler {
                    pos = (35, 17)
                    pack = Pack.spr_ambient
                    id = 7
                    offset = -1
                    max_frames = 26
                    duration = 2
                }
                Anim dancer { pos = (65, 0); pack = Pack.spr_ambient; id = 6; max_frames = 35 }
                Anim musician_sn { pos = (50, 0); pack = Pack.spr_ambient; id = 9; max_frames = 11 }
                Anim musician_we { pos = (48, 4); pack = Pack.spr_ambient; id = 10; max_frames = 11 }
                Anim booth { pack = Pack.general; id = 114 }
            }
        }
        self.preview_config(p)
    }

    function preview_config(var p : building_static_params) {
        p.pavilion_preview(int2(-30, 15), int2(90, 45), int2(60, 60), int2(-60, 30), 0, 0)
        p.pavilion_preview(int2(30, 45), int2(0, 0), int2(-30, 15), int2(30, 75), 0, 0)
        p.pavilion_preview(int2(0, 30), int2(0, 90), int2(-30, 75), int2(90, 45), 2, 2)
        p.pavilion_preview(int2(-60, 60), int2(90, 45), int2(60, 30), int2(0, 90), 2, 2)
        p.pavilion_preview(int2(0, 60), int2(-60, 30), int2(-90, 45), int2(0, 90), 0, 0)
        p.pavilion_preview(int2(-60, 30), int2(30, 75), int2(0, 90), int2(-90, 45), 0, 0)
        p.pavilion_preview(int2(-90, 45), int2(30, 15), int2(0, 0), int2(-30, 75), 2, 2)
        p.pavilion_preview(int2(-30, 15), int2(-60, 60), int2(-90, 45), int2(60, 30), 2, 2)
    }

    function setup_preview_graphics(var p : PlannerPreview) {
        let size = int(building_params(BuildingType.pavillion).building_size)
        p.init_tiles(size, size)
    }

    function on_place_update_tiles(orientation, style : int) {
        self.remember_corner()
        b.orientation = b.tile.venue_map_orientation(VenueModeOrientation.pavilion)
        place_plaza(*b)
        let layout = layout_for(layouts, b.orientation % 8)
        self.place_garden(layout.garden)
        self.place_garden(layout.other_garden)
        b.place_part(b.tile + layout.stage, settings.stage_size, b.params().first_image("base"))
        self.place_booth(layout.booth)
        self.latch_stand(layout)
        self.draw_stand(b.orientation / 2)
    }

    function on_post_load() {
        if (!self.has_stand()) {
            self.latch_stand(layout_for(layouts, b.orientation % 8))
        }
        super.on_post_load()
    }

    function update_map_orientation(orientation : int) {
        if (b.is_main) {
            turn_plaza(*b, self.corner(), false)
            self.draw_stand(b.orientation / 2)
        }
    }

    function spawn_figure() {
        if (!b.is_main) {
            return
        }
        let venue = b.entertainment()
        if (!self.send_performer(FigureType.juggler, int(venue.juggler_visited), BuildingSlot.juggler)
                && !self.send_performer(FigureType.musician, int(venue.musician_visited), BuildingSlot.musician)) {
            self.send_performer(FigureType.dancer, int(venue.dancer_visited), BuildingSlot.dancer)
        }
    }

    function update_day() {
        b.base_update_day()
        var venue = b.entertainment()
        venue.num_shows = uint8(show_goes_on(venue.juggler_visited) + show_goes_on(venue.musician_visited)
            + show_goes_on(venue.dancer_visited))
    }

    function update_month() {
        var venue = b.entertainment()
        venue.play_index = uint8(b.pavilion_play_roll())
    }

    function update_count() {
        b.base_update_count()
        if (b.num_workers > 0) {
            count_active(BuildingType.booth)
            count_active(BuildingType.bandstand)
        }
    }
}
