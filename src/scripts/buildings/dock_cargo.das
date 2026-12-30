module dock_cargo

require stores
require dock_ships

struct HaulConfig {
    load : int = 100
    loads_per_trip : int = 4
    room_capacity : int = 400
    empty_room_bonus : int = 8
    open_room_bonus : int = 4
    stocked_room_bonus : int = 1
}

struct Errand {
    goods : Resource
    yard_id : int
}

let haul_settings = HaulConfig()

function haul_amount() : int {
    let og_haul = haul_settings.loads_per_trip * haul_settings.load
    return game_feature("gameplay_change_dock_double_haul") ? 2 * og_haul : og_haul
}

function whole_loads(amount : int) : int {
    return max(amount, 0) / haul_settings.load
}

function sum_of_rooms(var yard : Building; value : block<(room : Building) : int>) : int {
    var sum = 0
    var room = yard.next_part()
    while (room != null) {
        sum += invoke(value, *room)
        room = room.next_part()
    }
    return sum
}

function find_room(var yard : Building; suits : block<(room : Building) : bool>) : Building? {
    var room = yard.next_part()
    while (room != null && !invoke(suits, *room)) {
        room = room.next_part()
    }
    return room
}

function free_space(room : Building; goods : Resource) : int {
    let stored = room.goods_in_room
    if (stored == Resource.none) {
        return haul_settings.room_capacity
    }
    return stored == goods ? haul_settings.room_capacity - room.load_in_room : 0
}

function import_loads(var yard : Building; goods : Resource; offered : int) : int {
    if (!yard.accepts_goods(goods)) {
        return 0
    }
    let space = haul_settings.load * yard.sum_of_rooms($(room : Building) : int {
        return whole_loads(free_space(room, goods))
    })
    let yard_wants = yard.accepting_amount(goods) - yard.stock(goods)
    let city_wants = import_stock_limit(goods) - yards_stored(goods)
    return whole_loads(min(min(offered, space), min(yard_wants, city_wants)))
}

function unload_limit(ship : Figure; goods : Resource) : int {
    let hold & = unsafe(*ship.trade_ship_data())
    let limit = min(trade_quota_left(ship.trade_city_id, goods), ship.sell_room(goods))
    return has_import_budgets(hold) ? min(limit, import_budget(hold, goods) * haul_settings.load) : limit
}

function stock_to_keep(goods : Resource) : int {
    return trade_status(goods) == TradeStatus.export ? trading_amount(goods) : keep_for_export(goods)
}

function hold_is_full(ship : Figure) : bool {
    return !trade_limit_per_good() && int(ship.trade_ship_data().amount_bought) >= ship.hold_capacity
}

function load_limit(ship : Figure; goods : Resource; moored : bool) : int {
    let limit = min(min(haul_amount(), ship.buy_room(goods)), yards_stored(goods) - stock_to_keep(goods))
    return (moored && !trade_limit_per_good()
        ? min(limit, ship.hold_capacity - int(ship.trade_ship_data().amount_bought)) : limit)
}

function ship_sells(ship : Figure; dock : Building; goods : Resource) : bool {
    return can_import_from(ship.trade_city_id, goods) && dock.dock_accepts(int(goods)) && ship.sell_room(goods) > 0
}

function ship_buys(ship : Figure; dock : Building; goods : Resource) : bool {
    return can_export_to(ship.trade_city_id, goods) && dock.dock_accepts(int(goods)) && ship.buy_room(goods) > 0
}

function next_in_turn(next_goods : block<() : Resource>; suits : block<(goods : Resource) : bool>) : Resource {
    var goods = invoke(next_goods)
    for (_ in int(Resource.grain)..RESOURCES_MAX) {
        if (invoke(suits, goods)) {
            break
        }
        goods = invoke(next_goods)
    }
    return invoke(suits, goods) ? goods : Resource.none
}

function nearest_yard(docker : Figure; dock : Building; bonus_of : block<(var yard : Building) : int>) : int {
    var search = StoreSearch()
    each_building(BuildingType.storage_yard, $(var yard : Building) {
        let bonus = yard.gives_to_docks(int(dock.road_network_id)) ? invoke(bonus_of, yard) : 0
        if (bonus > 0) {
            search.consider(yard, entry_detour(dock, yard) + docker.tile.distance_to(yard.tile) - bonus)
        }
    })
    return search.building_id
}

function room_bonus(room : Building; goods : Resource) : int {
    if (room.goods_in_room == Resource.none) {
        return haul_settings.empty_room_bonus
    }
    return free_space(room, goods) > 0 ? haul_settings.open_room_bonus : 0
}

function yard_for_import(docker : Figure; dock : Building; goods : Resource) : int {
    return nearest_yard(docker, dock, $(var yard : Building) : int {
        if (yard.num_workers <= 0 || yard.empties_all || yard.import_loads(goods, haul_amount()) == 0) {
            return 0
        }
        return yard.sum_of_rooms($(room : Building) : int { return room_bonus(room, goods) })
    })
}

function yard_for_export(docker : Figure; dock : Building; goods : Resource) : int {
    return nearest_yard(docker, dock, $(var yard : Building) : int {
        if (yard.stock(goods) < haul_settings.load) {
            return 0
        }
        return yard.sum_of_rooms($(room : Building) : int {
            return room.goods_in_room == goods ? haul_settings.stocked_room_bonus : 0
        })
    })
}

function import_errand(docker : Figure; dock : Building; ship : Figure) : Errand {
    let hold & = unsafe(*ship.trade_ship_data())
    if (!has_import_budgets(hold)) {
        let goods = next_in_turn($() : Resource { return next_docker_import() },
            $(goods : Resource) : bool { return ship_sells(ship, dock, goods) })
        return Errand(goods = goods, yard_id = goods != Resource.none ? yard_for_import(docker, dock, goods) : 0)
    }
    for (budget in hold.import_budgets) {
        let goods = as_resource(int(budget.resource))
        if (goods != Resource.none && int(budget.remaining_chunks) > 0 && ship_sells(ship, dock, goods)) {
            let yard_id = yard_for_import(docker, dock, goods)
            if (yard_id != 0) {
                return Errand(goods = goods, yard_id = yard_id)
            }
        }
    }
    return Errand()
}

function export_errand(docker : Figure; dock : Building; ship : Figure) : Errand {
    let goods = next_in_turn($() : Resource { return next_docker_export() },
        $(goods : Resource) : bool { return ship_buys(ship, dock, goods) })
    return Errand(goods = goods, yard_id = goods != Resource.none ? yard_for_export(docker, dock, goods) : 0)
}

function room_for_import(var yard : Building; goods : Resource) : Building? {
    var started = yard.find_room($(room : Building) : bool {
        return room.goods_in_room == goods && free_space(room, goods) >= haul_settings.load
    })
    if (started != null) {
        return started
    }
    return yard.find_room($(room : Building) : bool { return room.goods_in_room == Resource.none })
}

function room_for_export(var yard : Building; goods : Resource) : Building? {
    return yard.find_room($(room : Building) : bool {
        return room.goods_in_room == goods && room.load_in_room >= haul_settings.load
    })
}

function import_into_yard(var yard : Building; ship : Figure; goods : Resource; offered : int) : int {
    var delivered = 0
    if (yard.serves_docks) {
        for (_load in range(yard.import_loads(goods, min(offered, unload_limit(ship, goods))))) {
            var room = yard.room_for_import(goods)
            if (room == null || !count_traded(ship.trade_city_id, goods, haul_settings.load)) {
                break
            }
            room.import_into_room(goods)
            delivered += haul_settings.load
        }
    }
    return delivered
}

function export_from_yard(var yard : Building; ship : Figure; goods : Resource; moored : bool) : int {
    var taken = 0
    if (yard.serves_docks) {
        for (_load in range(whole_loads(load_limit(ship, goods, moored)))) {
            var room = yard.room_for_export(goods)
            if (room == null || !count_traded(ship.trade_city_id, goods, haul_settings.load)) {
                break
            }
            room.export_from_room(goods)
            taken += haul_settings.load
        }
    }
    return taken
}

function use_import_budget(var hold : TradeShipData; goods : Resource) {
    for (budget in hold.import_budgets) {
        if (int(budget.resource) == int(goods) && int(budget.remaining_chunks) > 0) {
            budget.remaining_chunks = uint8(int(budget.remaining_chunks) - 1)
            break
        }
    }
}

[script_call]
function docker_haul_amount() : int {
    return haul_amount()
}

[script_call]
function docker_import_loads(yard_id, goods, offered : int) : int {
    return import_loads(unsafe(get_building(yard_id)), as_resource(goods), offered)
}
