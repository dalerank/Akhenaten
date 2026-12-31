module player_orders

require engine_natives
require game/script_events
require game/buildings/recruiter_orders
require game/buildings/roadblock
require game/city/industry_management

[on_event]
function on_import(ev : event_player_cycle_trade_import) {
    city_resource_cycle_trade_import(int(ev.resource))
}

[on_event]
function on_export(ev : event_player_cycle_trade_export) {
    city_resource_cycle_trade_export(int(ev.resource))
}

[on_event]
function on_trading_amount(ev : event_player_change_trading_amount) {
    city_resource_change_trading_amount(int(ev.resource), ev.delta)
}

[on_event]
function on_stockpile(ev : event_player_toggle_stockpiled) {
    city_resource_toggle_stockpiled(int(ev.resource))
}

[on_event]
function on_storage_cycle(ev : event_player_storage_cycle_state) {
    get_building(ev.bid).storage_cycle(ev.resource)
}

[on_event]
function on_storage_step(ev : event_player_storage_change_state) {
    get_building(ev.bid).storage_step(ev.resource, ev.increase)
}

[on_event]
function on_storage_empty_all(ev : event_player_storage_toggle_empty_all) {
    get_building(ev.bid).storage_toggle_empty_all()
}

[on_event]
function on_storage_accept_none(ev : event_player_storage_accept_none) {
    get_building(ev.bid).storage_accept_none()
}

[on_event]
function on_bazaar_accept_none(ev : event_player_bazaar_accept_none) {
    get_building(ev.bid).bazaar_accept_none()
}

[on_event]
function on_bazaar_good(ev : event_player_bazaar_toggle_good) {
    get_building(ev.bid).bazaar_toggle_good(ev.resource)
}

[on_event]
function on_bazaar_desired_variety(ev : event_player_bazaar_set_desired_variety) {
    get_building(ev.bid).bazaar_desired_variety = ev.value
}

[on_event]
function on_bazaar_min_variety(ev : event_player_bazaar_set_min_variety) {
    get_building(ev.bid).bazaar_min_variety = ev.value
}

[on_event]
function on_dock_accept_all(ev : event_player_dock_accept_all) {
    get_building(ev.bid).dock_accept_all()
}

[on_event]
function on_dock_accept_none(ev : event_player_dock_accept_none) {
    get_building(ev.bid).dock_accept_none()
}

[on_event]
function on_dock_good(ev : event_player_dock_toggle_good) {
    get_building(ev.bid).dock_toggle_good(ev.resource)
}

[on_event]
function on_roadblock(ev : event_player_roadblock_toggle_permission) {
    get_building(ev.bid).toggle_pass(ev.permission)
}

[on_event]
function on_recruiter(ev : event_player_recruiter_set_priority) {
    get_building(ev.bid).set_recruiter_priority(ev.priority)
}

[on_event]
function on_mothball(ev : event_player_building_mothball_toggle) {
    if (get_building(ev.bid).max_workers != 0) {
        get_building(ev.bid).mothball_toggle()
    }
}

[on_event]
function on_mothball_all(ev : event_player_industry_office_mothball_all) {
    mothball_managed_industry(ev.bid, ev.mothball)
}

[on_event]
function on_batalion_home(ev : event_player_batalion_return_home) {
    formation_batalion_idx_return_to_fort(ev.index)
}

[on_event]
function on_batalion_service(ev : event_player_batalion_set_empire_service) {
    formation_batalion_idx_set_empire_service(ev.index, ev.value)
}

[on_event]
function on_distant_battle(ev : event_player_dispatch_distant_battle) {
    imperial_dispatch_distant_battle()
}

[on_event]
function on_request(ev : event_player_request_dispatch) {
    scenario_request_dispatch(ev.index)
}

[on_event]
function on_fleet_home(ev : event_player_fleet_ship_return_to_dock) {
    fleet_ship_return_to_dock(ev.index)
}

[on_event]
function on_warship_order(ev : event_player_warship_set_order) {
    set_warship_order(ev.fid, ev.order)
}
