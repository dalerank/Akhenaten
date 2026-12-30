module trade_ship

require service_walker
require figure_config
require ../buildings/dock_ships.das

struct Config {
    launch_ticks : int = 20
    look_around_ticks : int = 40
    idle_ticks : int = 10
    budget_load : int = 100
}

let settings = Config()
let unloading_actions = fixed_array(DockerAction.import_queue, DockerAction.import_going_to_warehouse,
    DockerAction.import_at_warehouse, DockerAction.import_returning)
let loading_actions = fixed_array(DockerAction.export_queue, DockerAction.export_going_to_warehouse,
    DockerAction.export_at_warehouse, DockerAction.export_returning)

function docker_rule(state : int) : TradeShipRule {
    for (unloading, loading in unloading_actions, loading_actions) {
        if (state == int(unloading)) {
            return TradeShipRule.buying
        } elif (state == int(loading)) {
            return TradeShipRule.selling
        }
    }
    return TradeShipRule.none
}

function trade_rule(var dock : Building) : TradeShipRule {
    let pier = dock.state == BuildingState.valid ? dock.dock_data() : null
    if (pier == null) {
        return TradeShipRule.buying
    }
    for (id in pier.docker_ids) {
        let docker = figure_at(int(id))
        let rule = docker != null ? docker_rule(int(docker.action_state)) : TradeShipRule.none
        if (rule != TradeShipRule.none) {
            return rule
        }
    }
    return TradeShipRule.none
}

function full_hold(ship : Figure) : int {
    var units = 0
    if (trade_limit_per_good()) {
        for (budget in ship.trade_ship_data().import_budgets) {
            units += int(budget.resource) != 0 ? int(budget.remaining_chunks) * settings.budget_load : 0
        }
    }
    return units > 0 ? units : ship.hold_capacity
}

[script_call]
function ship_trade_rule(id : int) : int {
    return int(trade_rule(*unsafe(get_figure(id)).target_building))
}

[figure(type=trade_ship)]
struct TradeShip : ServiceWalker {
    function config(var p : figure_trade_ship_static_params) {
        p {
            category = FigureCategory.citizen
            max_damage = 250
            terrain_usage = TerrainUsage.any

            animations {
                Anim walk { pack = Pack.spr_main; id = 123; max_frames = 4; duration = 4 }
                Anim death { pack = Pack.spr_main; id = 124; max_frames = 8 }
                Anim idle { pack = Pack.spr_main; id = 125; max_frames = 1 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.trade_ship) }
            }

            sounds {
                Sound barge_have_no_place_for_dock { file = "barge_e01.wav"; text = "#barge_have_no_place_for_dock" }
                Sound barge_docked_wait_for_dockpushers { file = "barge_e02.wav"; text = "#barge_docked_wait_for_dockpushers" }
                Sound barge_city_not_trades { file = "barge_e03.wav"; text = "#barge_city_not_trades" }
                Sound barge_i_like_to_trage { file = "barge_e04.wav"; text = "#barge_i_like_to_trage" }
                Sound barge_amazing_trades { file = "barge_e05.wav"; text = "#barge_amazing_trades" }
            }

            max_capacity = 1200
        }
    }

    function begin(action : TradeShipAction) {
        f.advance_action(int(action))
    }

    function waited(ticks : int) : bool {
        f.wait_ticks = int16(int(f.wait_ticks) + 1)
        return int(f.wait_ticks) > ticks
    }

    function sail_away() {
        self.begin(TradeShipAction.leaving)
        f.set_destination(river_exit())
    }

    function give_up() {
        f.send_trader_home()
        self.sail_away()
    }

    function seek_dock() : bool {
        if (!f.seek_free_dock()) {
            return false
        }
        self.begin(TradeShipAction.going_to_dock)
        return true
    }

    function seek_queue() : bool {
        if (!f.seek_dock_queue()) {
            return false
        }
        self.begin(TradeShipAction.going_to_dock_queue)
        return true
    }

    function try_next_dock() {
        let next = pier_index(int(f.destination_building_id)) + 1
        var hold = f.trade_ship_data()
        hold.ship_dock_index = uint8(next)
        hold.failed_dock_attempts = uint8(0)
        f.destination_building_id = uint16(0)
        if (next < OG_PIERS) {
            self.begin(TradeShipAction.created)
        } else {
            self.give_up()
        }
        f.wait_ticks = int16(0)
    }

    function launch() {
        var hold = f.trade_ship_data()
        f.set_load(f.resource, full_hold(*f))
        hold.amount_bought = uint16(0)
        if (self.waited(settings.launch_ticks)) {
            f.wait_ticks = int16(0)
            if (self.seek_dock() || self.seek_queue()) {
                return
            }
            self.sail_away()
        }
        f.set_animation_frame(0)
    }

    function sail() : int {
        f.move_ticks(1)
        f.height_adjusted_ticks = uint8(0)
        let direction = int(f.direction)
        if (direction == DIR_REROUTE) {
            f.route_remove()
        }
        return direction
    }

    function leave_refusing_dock(var dock : Building) {
        dock.release_pier(*f)
        if (f.seek_free_dock() || self.seek_queue()) {
            f.route_remove()
        } else {
            self.give_up()
        }
        f.wait_ticks = int16(0)
    }

    function look_for_better_dock(dock : Building) {
        if (self.waited(settings.look_around_ticks)) {
            f.wait_ticks = int16(0)
            if (f.seek_better_dock(dock)) {
                f.route_remove()
            }
        }
    }

    function sail_to_dock() {
        let direction = self.sail()
        if (direction == DIR_NONE) {
            self.begin(TradeShipAction.moored)
        } elif (direction == DIR_CAN_NOT_REACH) {
            f.poof()
            warn_dock_blocked()
        }
        var dock = f.target_building
        if (dock.state != BuildingState.valid) {
            self.try_next_dock()
        } elif (dock.dock_data() != null && ship_routes_by_goods()) {
            if (dock.wants_ship(*f)) {
                self.look_for_better_dock(*dock)
            } else {
                self.leave_refusing_dock(*dock)
            }
        }
    }

    function has_pier(var dock : Building) : bool {
        let pier = dock.dock_data()
        return (dock.state == BuildingState.valid && pier != null && dock.num_workers > 0
            && int(pier.trade_ship) == int(f.id))
    }

    function is_done(var dock : Building) : bool {
        for (id in dock.dock_data().docker_ids) {
            let docker = figure_at(int(id))
            if (docker != null && int(docker.action_state) != int(DockerAction.idling)) {
                return false
            }
        }
        var hold = f.trade_ship_data()
        hold.failed_dock_attempts = uint8(int(hold.failed_dock_attempts) + 1)
        if (int(hold.failed_dock_attempts) < settings.idle_ticks) {
            return false
        }
        hold.failed_dock_attempts = uint8(settings.idle_ticks + 1)
        return true
    }

    function trade_at(var dock : Building) {
        if (!self.has_pier(dock)) {
            dock.release_pier(*f)
            self.try_next_dock()
        } elif (ship_routes_by_goods() && !dock.wants_ship(*f)) {
            f.trade_ship_data().failed_dock_attempts = uint8(0)
            self.give_up()
            dock.release_pier(*f)
            dock.clear_docker_queue()
            f.destination_building_id = uint16(0)
        } elif (self.is_done(dock)) {
            dock.clear_docker_queue()
            dock.release_pier(*f)
            self.try_next_dock()
        }
        f.direction = uint8(water_side(dock).ship_direction)
        f.set_animation_frame(0)
        forget_dock_blocked()
    }

    function leave_refusing_queue() : bool {
        var dock = f.target_building
        if (!ship_routes_by_goods() || dock.dock_data() == null || dock.wants_ship(*f)) {
            return false
        }
        if (self.seek_queue()) {
            f.route_remove()
        } else {
            self.give_up()
        }
        return true
    }

    function sail_to_queue() {
        let direction = self.sail()
        if (direction == DIR_NONE) {
            self.begin(TradeShipAction.anchored)
        } elif (direction == DIR_CAN_NOT_REACH) {
            f.poof()
        } elif (direction != DIR_REROUTE && self.waited(settings.look_around_ticks)) {
            f.wait_ticks = int16(0)
            if (self.seek_dock()) {
                f.route_remove()
            } else {
                self.leave_refusing_queue()
            }
        }
    }

    function wait_at_anchor() {
        if (self.waited(settings.look_around_ticks)) {
            if (self.seek_dock()) {
                return
            }
            if (!self.leave_refusing_queue() && f.tile.figure_id() != int(f.id)) {
                self.seek_queue()
            }
            f.wait_ticks = int16(0)
        }
        f.set_animation_frame(0)
    }

    function sail_home() {
        f.destination_building_id = uint16(0)
        if (f.do_goto(f.destination, int(TerrainUsage.any), -1, -1)) {
            self.begin(TradeShipAction.created)
            f.send_trader_home()
            f.poof()
        } elif (int(f.direction) == DIR_CAN_NOT_REACH) {
            f.send_trader_home()
            f.poof()
        }
    }

    function action() {
        f.set_move_type(MOVE_DEEPWATER)
        let state = int(f.action_state)
        if (state == int(TradeShipAction.created)) {
            self.launch()
        } elif (state == int(TradeShipAction.going_to_dock)) {
            self.sail_to_dock()
        } elif (state == int(TradeShipAction.moored)) {
            self.trade_at(*f.target_building)
        } elif (state == int(TradeShipAction.going_to_dock_queue)) {
            self.sail_to_queue()
        } elif (state == int(TradeShipAction.anchored)) {
            self.wait_at_anchor()
        } elif (state == int(TradeShipAction.leaving)) {
            self.sail_home()
        }
    }

    function phrase_key() : string {
        let state = int(f.action_state)
        if (state == int(TradeShipAction.leaving)) {
            return f.has_traded ? "barge_amazing_trades" : "barge_city_not_trades"
        } elif (state == int(TradeShipAction.moored)) {
            let rule = trade_rule(*f.target_building)
            if (rule == TradeShipRule.buying) {
                return "barge_docked_wait_for_dockpushers"
            } elif (rule == TradeShipRule.selling) {
                return "barge_have_no_place_for_dock"
            }
            return "barge_city_not_trades"
        }
        return "barge_i_like_to_trage"
    }
}
