module bandstand

require venue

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
        self.place_config(p)
    }

    function place_config(var p : building_static_params) {
        p.bandstand_item(0, BuildingType.gardens, int2(2, 1), false)
        p.bandstand_item(0, BuildingType.booth, int2(2, 0), false)
        p.bandstand_item(0, BuildingType.bandstand, int2(0, 0), true)
        p.bandstand_item(0, BuildingType.bandstand, int2(0, 1), false)
        p.bandstand_item(1, BuildingType.gardens, int2(1, 2), false)
        p.bandstand_item(1, BuildingType.booth, int2(2, 2), false)
        p.bandstand_item(1, BuildingType.bandstand, int2(1, 0), true)
        p.bandstand_item(1, BuildingType.bandstand, int2(2, 0), false)
        p.bandstand_item(2, BuildingType.gardens, int2(2, 1), false)
        p.bandstand_item(2, BuildingType.booth, int2(2, 2), false)
        p.bandstand_item(2, BuildingType.bandstand, int2(0, 1), true)
        p.bandstand_item(2, BuildingType.bandstand, int2(0, 2), false)
        p.bandstand_item(3, BuildingType.gardens, int2(1, 2), false)
        p.bandstand_item(3, BuildingType.booth, int2(0, 2), false)
        p.bandstand_item(3, BuildingType.bandstand, int2(1, 0), true)
        p.bandstand_item(3, BuildingType.bandstand, int2(0, 0), false)
    }

    function setup_preview_graphics(var p : PlannerPreview) {
        let size = int(building_params(BuildingType.bandstand).building_size)
        p.init_tiles(size, size)
    }

    function update_day() {
        b.base_update_day()
        var venue = b.entertainment()
        venue.num_shows = uint8(self.juggler_show() + self.musician_show())
    }
}
