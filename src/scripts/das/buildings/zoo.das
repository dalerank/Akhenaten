module zoo

require service
require building_config
require trade_hints

struct Config {
    spawn_delays : int[5] = fixed_array(7, 15, 30, 50, 80)
    feed_per_trip : int[5] = fixed_array(20, 20, 20, 40, 60)
}

let settings = Config()

[building(type=zoo)]
struct Zoo : ServiceBuilding {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.expansion, id = 6)
            animations.base = Anim(pack = Pack.expansion, id = 6)
            animations.work = Anim(pack = Pack.expansion, id = 6, offset = 1, max_frames = 19, duration = 3, can_reverse = true)
            overlay_anims.gamemeat = OverlayAnim(pos = int2(90, 70), pack = Pack.general, id = 205, resource = Resource.gamemeat, stack = true, step = int2(5, -5), max_count = 8, default_active = true)
            overlay_anims.straw = OverlayAnim(pos = int2(100, 78), pack = Pack.general, id = 206, resource = Resource.straw, stack = true, step = int2(5, -5), max_count = 8, default_active = true)
            input.resource = Resource.gamemeat
            input.resource_second = Resource.straw
            meta.text_id = 308
            meta.help_link = "message_building_zoo"
            building_size = 6
            labor_category = LaborCategory.entertainment
            min_houses_coverage = 51
            city_sound = "zoo"
            cost.set(500, 1500, 2000, 2200, 2600)
            desirability.value.set(-6)
            desirability.step.set(1)
            desirability.step_size.set(2)
            desirability.radius.set(3)
            laborers.set(30)
            fire_risk.set(5, 5, 5, 5, 7)
            damage_risk.set(5, 5, 5, 5, 7)
            flags.is_entertainment = true
        }
    }

    function hint_game_meat() {
        let can_import = could_import_resource(Resource.gamemeat)
        if (!can_import && can_produce_resource(Resource.gamemeat)) {
            show_construction_warning("#build_hunting_lodge")
        } elif (can_import && !can_import_resource(Resource.gamemeat)) {
            show_construction_warning("#game_meat_import_trade_route")
        } elif (can_import && !is_imported(Resource.meat)) {
            show_construction_warning("#build_hunting_lodge_or_import")
        }
    }

    function hint_straw() {
        if (can_produce_resource(Resource.grain)) {
            show_construction_warning("#build_grain_farm")
        } else {
            hint_import(Resource.straw, "#import_straw_trade_route", "#import_straw_overseer")
        }
    }

    function on_place_checks() {
        if (editor_is_active() || yards_stored(Resource.gamemeat) > 0) {
            return
        }
        show_construction_warning("#building_needs_game_meat")
        if (count_total_industry(Resource.gamemeat) > 0) {
            return
        }
        self.hint_game_meat()
        if (count_active_industry(Resource.grain) > 0 || yards_stored(Resource.straw) > 0) {
            return
        }
        show_construction_warning("#building_needs_straw")
        self.hint_straw()
    }

    function has_feed(amount : int) : bool {
        return b.stored_resource(Resource.gamemeat) >= amount && b.stored_resource(Resource.straw) >= amount
    }

    function spawn_figure() {
        if (!self.ready_to_serve() || !self.spawn_day_passed(by_workers(settings.spawn_delays, b.worker_percentage))) {
            return
        }
        let feed = by_difficulty(settings.feed_per_trip)
        if (self.has_feed(feed)) {
            b.consume_resource(Resource.gamemeat, feed)
            b.consume_resource(Resource.straw, feed)
            self.send_service_walker(FigureType.zookeeper, int(EntertainerAction.roaming))
        }
    }

    function update_day() {
        b.base_update_day()
        var shows = b.entertainment()
        let visited = int(shows.juggler_visited)
        shows.num_shows = uint8(visited > 0 ? 1 : 0)
        shows.juggler_visited = uint8(max(visited - 1, 0))
    }

    function update_graphic() {
        b.base_update_graphic()
        b.set_animation(b.play_animation && self.has_feed(1) ? "work" : "none")
    }
}
