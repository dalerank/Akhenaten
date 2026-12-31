module cartpusher_walker

require cart_walker
require engine_natives
require ../buildings/stores.das

struct Config {
    farm_reach : int = 64
}

struct CartTarget {
    building_id : int
    action : CartpusherAction
}

let settings = Config()

function takes_gold(palace : Building; network : int) : bool {
    return (palace.state == BuildingState.valid && palace.num_workers > 0 && palace.has_road_access
        && int(palace.distance_from_entry) > 0 && int(palace.road_network_id) == network)
}

function is_near_enough(home, store : Building) : bool {
    let delivers_close = home.is_farm || home.building_type == BuildingType.fishing_wharf
    return (!delivers_close || !game_feature.gameplay_change_farms_deliver_close
        || route_length(home, store) < settings.farm_reach)
}

function find_granary(home : Building; var shipment : Shipment) : int {
    for (even_stockpiled in fixed_array(false, true)) {
        let granary = shipment.to_granary(even_stockpiled)
        if (granary != 0 && is_near_enough(home, get_building(granary))) {
            return granary
        }
    }
    return 0
}

function find_target(home : Building; var shipment : Shipment) : CartTarget {
    if (shipment.resource == Resource.gold) {
        let palace_id = city_get_palace_id()
        if (palace_id != 0 && takes_gold(get_building(palace_id), shipment.network)) {
            return CartTarget(building_id = palace_id, action = CartpusherAction.delivering_gold)
        }
    }
    if (shipment.resource == Resource.weapons || shipment.resource == Resource.chariots) {
        let recruiter = shipment.to_consumer(BuildingType.recruiter)
        if (recruiter != 0) {
            return CartTarget(building_id = recruiter, action = CartpusherAction.delivering_to_recruiter)
        }
    }
    let workshop = shipment.to_workshop(true)
    if (workshop != 0) {
        return CartTarget(building_id = workshop, action = CartpusherAction.delivering_to_workshop)
    }
    let yard = shipment.to_yard()
    if (yard != 0) {
        return CartTarget(building_id = yard, action = CartpusherAction.delivering_to_warehouse)
    }
    return CartTarget(building_id = find_granary(home, shipment), action = CartpusherAction.delivering_to_granary)
}

function plan_delivery(var f : Figure) {
    f.set_destination(Tile())
    if (f.resource == Resource.none || f.load == 0) {
        f.advance_action(int(CartpusherAction.returning))
        return
    }
    let home = f.home
    var shipment = Shipment(resource = f.resource, from = f.tile, network = f.tile.road_network,
        entry_distance = int(home.distance_from_entry))
    let target = find_target(*home, shipment)
    f.set_destination_building(target.building_id)
    if (target.building_id != 0) {
        f.advance_action(int(target.action))
    } else {
        f.min_max_seen = uint8(shipment.understaffed > 0 ? 2 : 1)
        f.advance_action(int(CommonAction.recalculate))
    }
}

[script_call]
function plan_cart_delivery(id : int) {
    plan_delivery(get_figure(id))
}

[script_call]
function unload_cart(id : int) {
    var f & = unsafe(get_figure(id))
    var target = f.target_building
    if (f.hand_over(*target, int(CartpusherAction.returning))) {
        return
    }
    if (target.is_store) {
        plan_delivery(f)
    } else {
        f.advance_action(int(CommonAction.recalculate))
    }
}

[figure(type=cart_pusher)]
struct CartpusherWalker : CartWalker {
    function config(var p : figure_cartpusher_static_params) {
        p.cart_config()
        p {
            record_path = true

            animations {
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.cart_pusher) }
            }

            wait_on_calculate_destination = 30
        }
    }

    function action_phrase() : string {
        let action = int(f.action_state)
        if (action == int(CartpusherAction.wait_for_ferry) || action == int(CartpusherAction.getting_food)
                || action == int(CartpusherAction.getting_resource)) {
            return "cartpusher_road_too_long"
        } elif (action == int(CommonAction.recalculate) || action == int(CartpusherAction.initial)) {
            return f.min_max_seen == uint8(2) ? "cartpusher_have_no_place_for_goods" : "cartpusher_i_have_time_for_rest"
        } elif (action == int(CartpusherAction.at_warehouse) || action == int(CartpusherAction.at_granary)
                || action == int(CartpusherAction.at_workshop) || action == int(CartpusherAction.at_recruiter)
                || action == int(CartpusherAction.at_warehouse_legacy) || action == int(CartpusherAction.at_granary_legacy)
                || action == int(CartpusherAction.at_workshop_legacy) || action == int(CartpusherAction.unloading_gold)) {
            return "cartpusher_have_no_place_for_goods"
        } elif (action == int(CartpusherAction.returning) || action == int(CartpusherAction.returning_legacy)
                || action == int(CartpusherAction.returning_empty) || action == int(CartpusherAction.returning_with_food)) {
            return "cartpusher_back_to_home"
        } elif (action == int(CartpusherAction.delivering_to_warehouse) || action == int(CartpusherAction.delivering_to_granary)
                || action == int(CartpusherAction.delivering_to_workshop) || action == int(CartpusherAction.delivering_to_recruiter)
                || action == int(CartpusherAction.delivering_to_warehouse_legacy) || action == int(CartpusherAction.delivering_to_granary_legacy)
                || action == int(CartpusherAction.delivering_to_workshop_legacy) || action == int(CartpusherAction.delivering_gold)
                || action == int(CartpusherAction.delivering_resource)) {
            return self.delivery_phrase()
        }
        return ""
    }
}
