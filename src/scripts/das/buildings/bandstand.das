module bandstand

require venue

[building(type=bandstand)]
struct Bandstand : Venue {
    function config(var p : building_static_params) {
        with (p) {
            animations.booth = Anim(pack = Pack.general, id = 114)
            animations.square = Anim(pack = Pack.general, id = 58)
            animations.stand_sn_s = Anim(pack = Pack.general, id = 92)
            animations.stand_sn_n = Anim(pack = Pack.general, id = 92, offset = 1)
            animations.stand_we_w = Anim(pack = Pack.general, id = 92, offset = 2)
            animations.stand_we_e = Anim(pack = Pack.general, id = 92, offset = 3)
            animations.juggler = Anim(pos = int2(35, 15), pack = Pack.spr_ambient, id = 7, max_frames = 26, duration = 2, internal_offset = true)
            animations.musician_sn = Anim(pos = int2(-10, -36), pack = Pack.spr_ambient, id = 10, max_frames = 11, duration = 3)
            animations.musician_we = Anim(pos = int2(30, 10), pack = Pack.spr_ambient, id = 9, max_frames = 11, duration = 3, internal_offset = true)
            city_sound = "bandstand"
            overlay = Overlay.bandstand
            labor_category = LaborCategory.entertainment
            min_houses_coverage = 100
            fire_proof = true
            meta.text_id = 71
            meta.help_link = "message_building_bandstand"
            info_sound = "Wavs/music_r.wav"
            building_size = 3
            cost.set(30, 50, 100, 150, 200)
            desirability.value.set(4)
            desirability.step.set(1)
            desirability.step_size.set(-1)
            desirability.radius.set(4)
            laborers.set(12)
            fire_risk.set(4)
            damage_risk.set(3)
            flags.no_map_edge_margin = true
            flags.is_entertainment = true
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
