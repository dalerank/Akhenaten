module docker_walker

require cart_walker
require ../buildings/dock_cargo.das

struct Config {
    ships_for_more_help : int = 60
    long_haul_tiles : int = 25
    queue_ticks : int = 80
    og_export_queue_ticks : int = 20
    yard_ticks : int = 10
    ferry_ticks : int = 100
    busy_ticks : int = 120
    max_recalculations : int = 5
}

struct DockerData {
    export_cargo : bool
}

let settings = Config()

function is_trading_ship(ship : Figure?) : bool {
    return (ship != null && ship.figure_type == FigureType.trade_ship && !ship.has_traded_max
        && int(ship.action_state) != int(TradeShipAction.leaving))
}

function ship_at(var dock : Building) : Figure? {
    return figure_at(int(dock.dock_data().trade_ship))
}

function moored_ship(var dock : Building) : Figure? {
    var ship = ship_at(dock)
    return ship != null && int(ship.action_state) == int(TradeShipAction.moored) ? ship : null
}

function has_queued_docker(pier : DockData) : bool {
    let docker = figure_at(int(pier.queued_docker_id))
    if (docker == null) {
        return false
    }
    let state = int(docker.action_state)
    for (id in pier.docker_ids) {
        if (int(id) == int(docker.id)) {
            return state == int(DockerAction.import_queue) || state == int(DockerAction.export_queue)
        }
    }
    return false
}

[figure(type=docker)]
struct DockerWalker : ServiceWalker {
    d : DockerData?

    function config(var p : figure_static_params) {
        p {
            use_cart = true
            docker_cart = true
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            can_cross_ferry = true
            boards_ferry = true
            ferry_wait_action = int(DockerAction.wait_for_ferry)
            ferry_ride_action = int(DockerAction.on_ferry)
            ferry_reroute_action = int(DockerAction.idling)

            animations {
                Anim walk { pack = Pack.spr_main; id = 43; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 44; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.docker) }
            }

            sounds {
                Sound docker_need_more_help { file = "dockpusher_e01.wav"; text = "#docker_need_more_help" }
                Sound docker_wait_until_space_opens_up { file = "dockpusher_e02.wav"; text = "#docker_wait_until_space_opens_up" }
                Sound docker_cant_haul_goods_much_farther { file = "dockpusher_e03.wav"; text = "#docker_cant_haul_goods_much_farther" }
                Sound docker_road_too_long { file = "cartpusher_e03.wav"; text = "#cartpusher_road_too_long" }
                Sound docker_disease_risk { file = "docker_disease_risk.wav"; text = "#docker_disease_risk" }
                Sound docker_no_food_in_city { file = "docker_no_food_in_city.wav"; text = "#docker_no_food_in_city" }
                Sound docker_city_have_no_army { file = "docker_city_have_no_army.wav"; text = "#docker_city_have_no_army" }
                Sound docker_need_workers { file = "docker_need_workers.wav"; text = "#docker_need_workers" }
                Sound docker_gods_are_angry { file = "docker_gods_are_angry.wav"; text = "#docker_gods_are_angry" }
                Sound docker_city_is_bad { file = "docker_city_is_bad.wav"; text = "#docker_city_is_bad" }
                Sound docker_much_unemployment { file = "docker_much_unemployment.wav"; text = "#docker_much_unemployment" }
                Sound docker_low_entertainment { file = "docker_low_entertainment.wav"; text = "#docker_low_entertainment" }
                Sound docker_city_is_good { file = "docker_city_is_good.wav"; text = "#docker_city_is_good" }
                Sound docker_city_is_amazing { file = "docker_city_is_amazing.wav"; text = "#docker_city_is_amazing" }
            }
        }
    }

    function begin(action : DockerAction) {
        f.advance_action(int(action))
    }

    function count_wait() : int {
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        return int(f.wait_ticks)
    }

    function head_home() {
        f.set_destination_building(int(f.home_building_id))
        f.set_destination(f.home.tile)
        self.begin(DockerAction.import_returning)
        f.wait_ticks = int16(0)
    }

    function head_to_yard(yard_id : int; action : DockerAction) {
        f.set_destination_building(yard_id)
        f.set_destination(get_building(yard_id).tile)
        self.begin(action)
        f.wait_ticks = int16(0)
    }

    function watch_pier(var dock : Building) {
        var pier = dock.dock_data()
        if (int(pier.num_ships) != 0) {
            pier.num_ships = uint8(int(pier.num_ships) - 1)
        }
        if (!is_trading_ship(ship_at(dock))) {
            pier.trade_ship = uint16(0)
        }
    }

    function return_cargo_to_ship(var dock : Building) {
        let sold = d.export_cargo
        d.export_cargo = false
        if (f.resource == Resource.none || f.load <= 0) {
            return
        }
        var ship = moored_ship(dock)
        if (ship != null && !sold) {
            ship.set_load(ship.resource, ship.load + f.load)
        }
        f.set_load(Resource.none, 0)
    }

    function take_import(var dock : Building) : bool {
        var ship = moored_ship(dock)
        if (ship == null || ship.load < haul_settings.load) {
            return false
        }
        let errand = import_errand(*f, dock, *ship)
        if (errand.yard_id == 0) {
            return false
        }
        let offered = min(min(haul_amount(), unload_limit(*ship, errand.goods)), ship.load)
        let amount = whole_loads(offered) * haul_settings.load
        if (amount == 0) {
            return false
        }
        ship.drop_load(amount)
        self.head_to_yard(errand.yard_id, DockerAction.import_queue)
        f.set_load(errand.goods, amount)
        d.export_cargo = false
        return true
    }

    function fetch_export(var dock : Building) {
        let ship = moored_ship(dock)
        if (ship == null || hold_is_full(*ship)) {
            return
        }
        let errand = export_errand(*f, dock, *ship)
        if (errand.yard_id != 0) {
            self.head_to_yard(errand.yard_id, DockerAction.export_going_to_warehouse)
            f.set_load(errand.goods, 0)
        }
    }

    function look_for_work(var dock : Building) {
        self.return_cargo_to_ship(dock)
        f.set_load(Resource.none, 0)
        f.set_animation_frame(0)
        if (!f.tile.has_terrain(TERRAIN_ROAD)) {
            f.poof()
        } elif (!self.take_import(dock)) {
            self.fetch_export(dock)
        }
    }

    function stand_in_queue(var pier : DockData?; next_action : DockerAction) {
        if (int(pier.queued_docker_id) <= 0) {
            pier.queued_docker_id = int16(int(f.id))
            f.wait_ticks = int16(0)
        }
        if (int(pier.queued_docker_id) != int(f.id)) {
            return
        }
        pier.num_ships = uint8(settings.busy_ticks)
        if (self.count_wait() >= settings.queue_ticks) {
            self.begin(next_action)
            f.wait_ticks = int16(0)
            pier.queued_docker_id = int16(0)
        }
    }

    function queue_with_import(var pier : DockData?) {
        f.set_animation_frame(0)
        self.stand_in_queue(pier, DockerAction.import_going_to_warehouse)
        if (int(pier.queued_docker_id) != int(f.id) && !has_queued_docker(*pier)) {
            pier.queued_docker_id = int16(0)
        }
    }

    function queue_with_export(var pier : DockData?) {
        self.stand_in_queue(pier, DockerAction.idling)
        if (self.count_wait() >= settings.og_export_queue_ticks) {
            self.begin(DockerAction.idling)
            f.wait_ticks = int16(0)
        }
        f.set_animation_frame(0)
    }

    function walk_to_yard(arrived : DockerAction) {
        var yard = f.target_building
        if (yard.state == BuildingState.valid) {
            f.walk_to_building(*yard, int(arrived), int(DockerAction.recalculate))
        } else {
            self.head_home()
        }
    }

    function walk_home(arrived : DockerAction) : bool {
        return f.walk_to_building(*f.home, int(arrived), int(DockerAction.recalculate))
    }

    function recalculate() {
        f.routing_try_reroute_counter = uint8(int(f.routing_try_reroute_counter) + 1)
        if (int(f.routing_try_reroute_counter) > settings.max_recalculations) {
            f.poof()
        } else {
            self.head_home()
        }
    }

    function unload_at_yard(var dock : Building) {
        f.set_animation_frame(0)
        if (self.count_wait() <= settings.yard_ticks) {
            return
        }
        var ship = moored_ship(dock)
        let goods = f.resource
        let delivered = ship != null ? import_into_yard(*f.target_building, *ship, goods, f.load) : 0
        if (delivered > 0) {
            f.drop_load(delivered)
            var hold = ship.trade_ship_data()
            hold.failed_dock_attempts = uint8(0)
            for (_load in range(whole_loads(delivered))) {
                use_import_budget(*hold, goods)
                ship.record_sold(goods)
            }
        }
        self.head_home()
        if (delivered > 0 && f.load <= 0) {
            self.fetch_export(dock)
        }
    }

    function load_at_yard(var dock : Building) {
        f.set_animation_frame(0)
        if (self.count_wait() <= settings.yard_ticks) {
            return
        }
        var ship = ship_at(dock)
        let moored = moored_ship(dock) != null
        let goods = f.resource
        let taken = ship != null ? export_from_yard(*f.target_building, *ship, goods, moored) : 0
        self.head_home()
        if (taken == 0) {
            f.set_load(Resource.none, 0)
            self.fetch_export(dock)
            return
        }
        if (moored) {
            var hold = ship.trade_ship_data()
            hold.failed_dock_attempts = uint8(0)
            hold.amount_bought = uint16(int(hold.amount_bought) + taken)
        }
        for (_load in range(whole_loads(taken))) {
            ship.record_bought(goods)
        }
        f.set_load(goods, taken)
        d.export_cargo = true
        self.begin(DockerAction.export_returning)
    }

    function wait_for_ferry() {
        f.set_animation_frame(0)
        if (self.count_wait() > settings.ferry_ticks) {
            f.wait_ticks = int16(0)
            if (!f.is_queued_for_ferry) {
                self.begin(DockerAction.idling)
            }
        }
    }

    function work(var dock : Building) {
        var pier = dock.dock_data()
        let state = int(f.action_state)
        if (state == int(DockerAction.recalculate)) {
            self.recalculate()
        } elif (state == int(DockerAction.idling)) {
            self.look_for_work(dock)
        } elif (state == int(DockerAction.import_queue)) {
            self.queue_with_import(pier)
        } elif (state == int(DockerAction.export_queue)) {
            self.queue_with_export(pier)
        } elif (state == int(DockerAction.import_going_to_warehouse)) {
            self.walk_to_yard(DockerAction.import_at_warehouse)
        } elif (state == int(DockerAction.export_going_to_warehouse)) {
            self.walk_to_yard(DockerAction.export_at_warehouse)
        } elif (state == int(DockerAction.export_returning)) {
            if (self.walk_home(DockerAction.export_queue)) {
                f.set_load(Resource.none, 0)
                d.export_cargo = false
            }
        } elif (state == int(DockerAction.import_returning)) {
            if (self.walk_home(DockerAction.idling)) {
                self.return_cargo_to_ship(dock)
            }
        } elif (state == int(DockerAction.import_at_warehouse)) {
            self.unload_at_yard(dock)
        } elif (state == int(DockerAction.export_at_warehouse)) {
            self.load_at_yard(dock)
        } elif (state == int(DockerAction.wait_for_ferry)) {
            self.wait_for_ferry()
        }
    }

    function before_action() {
        if (int(f.action_state) == int(DockerAction.idling)) {
            f.routing_try_reroute_counter = uint8(0)
        }
    }

    function action() {
        f.use_cart = true
        var dock = f.home
        if (dock.state != BuildingState.valid || dock.dock_data() == null) {
            f.poof()
            return
        }
        self.watch_pier(*dock)
        f.terrain_usage = uint8(int(TerrainUsage.roads))
        self.work(*dock)
        let state = int(f.action_state)
        f.set_flag(FIGURE_FLAG_INVISIBLE, state == int(DockerAction.idling) || state == int(DockerAction.import_queue)
            || state == int(DockerAction.on_ferry))
    }

    function animation() {
    }

    function destroy() {
        var pier = f.home.dock_data()
        if (pier == null) {
            return
        }
        for (id in pier.docker_ids) {
            if (int(id) == int(f.id)) {
                id = int16(0)
            }
        }
    }

    function phrase_key() : string {
        var keys : array<string>
        let state = int(f.action_state)
        let waiting = state == int(DockerAction.import_queue) || state == int(DockerAction.export_queue)
        let hauling = state == int(DockerAction.import_going_to_warehouse) || state == int(DockerAction.export_going_to_warehouse)
        keys.add_if(waiting, "docker_wait_until_space_opens_up")
        keys.add_if(f.home_dock_ships > settings.ships_for_more_help, "docker_need_more_help")
        keys.add_if(hauling && f.haul_distance >= settings.long_haul_tiles, "docker_cant_haul_goods_much_farther")
        keys.add_city_phrases("docker")
        keys.add_if(empty(keys), "docker_need_more_help")
        return keys.pick("")
    }
}
