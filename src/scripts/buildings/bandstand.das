module bandstand

require venue

let layouts = fixed_array(
    VenueLayout(orientation = 0, garden = int2(2, 1), booth = int2(2, 0),
        stand = int2(0, 0), stand_end = int2(0, 1)),
    VenueLayout(orientation = 1, garden = int2(1, 2), booth = int2(2, 2),
        stand = int2(1, 0), stand_end = int2(2, 0)),
    VenueLayout(orientation = 2, garden = int2(2, 1), booth = int2(2, 2),
        stand = int2(0, 1), stand_end = int2(0, 2)),
    VenueLayout(orientation = 3, garden = int2(1, 2), booth = int2(0, 2),
        stand = int2(1, 0), stand_end = int2(0, 0))
)

[building(type=bandstand)]
struct Bandstand : Venue {
    function config(var p : building_static_params) {
        p {
            building_size = 3
            cost = (30, 50, 100, 150, 200)
            laborers = 12
            fire_risk = 4
            damage_risk = 3
            city_sound = "bandstand"
            overlay = Overlay.bandstand
            labor_category = LaborCategory.entertainment
            min_houses_coverage = 100
            fire_proof = true
            info_sound = "Wavs/music_r.wav"

            meta { text_id = 71; help_link = "message_building_bandstand" }
            flags { no_map_edge_margin = true; is_entertainment = true }
            desirability { value = 4; step = 1; step_size = -1; radius = 4 }

            animations {
                Anim booth { pack = Pack.general; id = 114 }
                Anim square { pack = Pack.general; id = 58 }
                Anim stand_sn_s { pack = Pack.general; id = 92 }
                Anim stand_sn_n { pack = Pack.general; id = 92; offset = 1 }
                Anim stand_we_w { pack = Pack.general; id = 92; offset = 2 }
                Anim stand_we_e { pack = Pack.general; id = 92; offset = 3 }
                Anim juggler {
                    pos = (35, 15)
                    pack = Pack.spr_ambient
                    id = 7
                    max_frames = 26
                    duration = 2
                    internal_offset = true
                }
                Anim musician_sn { pos = (-10, -36); pack = Pack.spr_ambient; id = 10; max_frames = 11; duration = 3 }
                Anim musician_we {
                    pos = (30, 10)
                    pack = Pack.spr_ambient
                    id = 9
                    max_frames = 11
                    duration = 3
                    internal_offset = true
                }
            }
        }
    }

    function ghost_allow_tile(var p : PlannerPreview) {
        allow_road(p)
    }

    function setup_preview_graphics(var p : PlannerPreview) {
        let size = int(building_params(BuildingType.bandstand).building_size)
        p.init_tiles(size, size)
    }

    function update_day() {
        b.base_update_day()
        var venue = b.entertainment()
        venue.num_shows = uint8(show_goes_on(venue.juggler_visited) + show_goes_on(venue.musician_visited))
    }

    function on_place_update_tiles(orientation, style : int) {
        b.orientation = b.tile.venue_map_orientation(VenueModeOrientation.bandstand) / 2
        place_plaza(*b)
        let layout = layout_for(layouts, b.orientation % 4)
        self.place_garden(layout.garden)
        self.place_booth(layout.booth)
        self.latch_stand(layout)
        self.draw_stand(b.orientation)
    }

    function on_post_load() {
        if (!self.has_stand()) {
            self.latch_stand(layout_for(layouts, b.orientation % 4))
        }
        super.on_post_load()
    }

    function update_map_orientation(orientation : int) {
        turn_plaza(*b, self.corner(), false)
        self.draw_stand(b.orientation)
    }

    function spawn_figure() {
        if (!b.is_main) {
            return
        }
        let venue = b.entertainment()
        if (!self.send_performer(FigureType.juggler, int(venue.juggler_visited), BuildingSlot.juggler)) {
            self.send_performer(FigureType.musician, int(venue.musician_visited), BuildingSlot.musician)
        }
    }

    function update_count() {
        b.base_update_count()
        if (b.num_workers > 0) {
            count_active(BuildingType.booth)
        }
    }
}
