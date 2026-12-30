module zoo

require entertainment
require building_config
require trade_hints

struct Config {
    spawn_delays : int[5] = fixed_array(7, 15, 30, 50, 80)
    feed_per_trip : int[5] = fixed_array(20, 20, 20, 40, 60)
}

let settings = Config()

[building(type=zoo)]
struct Zoo : Entertainment {
    function config(var p : building_static_params) {
        p {
            building_size = 6
            cost = (500, 1500, 2000, 2200, 2600)
            laborers = 30
            fire_risk = (5, 5, 5, 5, 7)
            damage_risk = (5, 5, 5, 5, 7)
            labor_category = LaborCategory.entertainment
            min_houses_coverage = 51
            city_sound = "zoo"

            meta { text_id = 308; help_link = "message_building_zoo" }
            flags { is_entertainment = true }
            desirability { value = -6; step = 1; step_size = 2; radius = 3 }
            input { resource = Resource.gamemeat; resource_second = Resource.straw }

            animations {
                Anim preview { pack = Pack.expansion; id = 6 }
                Anim base { pack = Pack.expansion; id = 6 }
                Anim work {
                    pack = Pack.expansion
                    id = 6
                    offset = 1
                    max_frames = 19
                    duration = 3
                    can_reverse = true
                }
            }

            overlay_anims {
                OverlayAnim gamemeat {
                    pos = (90, 70)
                    pack = Pack.general
                    id = 205
                    resource = Resource.gamemeat
                    stack = true
                    step = (5, -5)
                    max_count = 8
                    default_active = true
                }
                OverlayAnim straw {
                    pos = (100, 78)
                    pack = Pack.general
                    id = 206
                    resource = Resource.straw
                    stack = true
                    step = (5, -5)
                    max_count = 8
                    default_active = true
                }
            }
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

    function add_resource(resource : int; amount : int) {
        if (resource == int(Resource.straw)) {
            b.store_resource(Resource.straw, amount)
        } elif (resource == int(Resource.gamemeat)) {
            b.store_resource(Resource.gamemeat, amount)
        }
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
