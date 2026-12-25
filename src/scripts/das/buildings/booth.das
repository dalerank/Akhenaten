module booth

require venue

struct Config {
    size : int = 2
    booth_offsets : int2[4] = fixed_array(int2(0, 0), int2(30, 15), int2(0, 30), int2(-30, 15))
}

let settings = Config()

[building(type=booth)]
struct Booth : Venue {
    function config(var p : building_static_params) {
        with (p) {
            animations.booth = Anim(pack = Pack.general, id = 114)
            animations.square = Anim(pack = Pack.general, id = 112)
            animations.juggler = Anim(pos = int2(35, 17), pack = Pack.spr_ambient, id = 7, offset = -1, max_frames = 26, duration = 2)
            city_sound = "booth"
            min_houses_coverage = 100
            labor_category = LaborCategory.entertainment
            meta.text_id = 72
            meta.help_link = "message_building_booth"
            info_sound = "Wavs/jugger_r.wav"
            building_size = settings.size
            cost.set(10, 20, 40, 80, 150)
            desirability.value.set(2)
            desirability.step.set(1)
            desirability.step_size.set(-1)
            desirability.radius.set(2)
            laborers.set(8)
            fire_risk.set(4)
            damage_risk.set(2)
            flags.no_map_edge_margin = true
            flags.is_entertainment = true
            flags.keeps_visitor_paths = true
        }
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

    function update_day() {
        b.base_update_day()
        var venue = b.entertainment()
        venue.num_shows = uint8(self.juggler_show())
    }

    function update_month() {
        b.base_update_month()
        var venue = b.entertainment()
        venue.play_index = uint8(b.booth_play_roll())
    }
}
