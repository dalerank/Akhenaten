module dock_ships

require stores

struct MooringConfig {
    unload_weight : int = 2
    load_weight : int = 1
    least_hold_room : int = 100
    mooring : int = 2
    queue : int = 3
    far_queue : int = 4
}

struct WaterSide {
    name : string
    step : int2
    ship_direction : int
}

struct ShipDeals {
    weight : int[RESOURCES_MAX]
}

struct Berth {
    dock_id : int
    tile : Tile
    score : int
    yard_distance : int
    ship_distance : int

    function is_worse(dock_score, to_yard, to_ship : int) : bool {
        if (dock_id == 0 || dock_score != score) {
            return dock_id == 0 || dock_score > score
        }
        return to_yard != yard_distance ? to_yard < yard_distance : to_ship < ship_distance
    }

    function consider(dock : Building; place : Tile; dock_score, to_yard, to_ship : int) {
        if (self.is_worse(dock_score, to_yard, to_ship)) {
            dock_id = int(dock.id)
            tile := place
            score = dock_score
            yard_distance = to_yard
            ship_distance = to_ship
        }
    }
}

let mooring_settings = MooringConfig()
let OG_PIERS = 10
let NO_YARD_DISTANCE = 10000
let dock_middle = int2(1, 1)
let water_sides = fixed_array(
    WaterSide(name = "top right", step = int2(0, -1), ship_direction = DIR_BOTTOM_RIGHT),
    WaterSide(name = "bottom right", step = int2(1, 0), ship_direction = DIR_BOTTOM_LEFT),
    WaterSide(name = "bottom left", step = int2(0, 1), ship_direction = DIR_TOP_LEFT),
    WaterSide(name = "top left", step = int2(-1, 0), ship_direction = DIR_TOP_RIGHT))

function water_side(dock : Building) : WaterSide {
    return water_sides[min(dock.orientation, length(water_sides) - 1)]
}

function berth_tile(dock : Building; tiles_out : int) : Tile {
    return dock.tile + (dock_middle + water_side(dock).step * tiles_out)
}

function has_import_budgets(hold : TradeShipData) : bool {
    for (budget in hold.import_budgets) {
        if (int(budget.resource) != 0) {
            return true
        }
    }
    return false
}

function import_budget(hold : TradeShipData; goods : Resource) : int {
    for (budget in hold.import_budgets) {
        if (int(budget.resource) == int(goods)) {
            return int(budget.remaining_chunks)
        }
    }
    return 0
}

function can_unload(ship : Figure; goods : Resource) : bool {
    let hold & = unsafe(*ship.trade_ship_data())
    return (can_import_from(ship.trade_city_id, goods)
        && (!has_import_budgets(hold) || (import_budget(hold, goods) > 0 && ship.sell_room(goods) > 0)))
}

function can_load(ship : Figure; goods : Resource) : bool {
    return (can_export_to(ship.trade_city_id, goods)
        && (trade_limit_per_good() ? ship.buy_room(goods) > 0
            : ship.hold_capacity - int(ship.trade_ship_data().amount_bought) >= mooring_settings.least_hold_room))
}

function deals_of(ship : Figure) : ShipDeals {
    var deals = ShipDeals()
    for (index in int(Resource.grain)..RESOURCES_MAX) {
        let goods = as_resource(index)
        deals.weight[index] = (can_unload(ship, goods) ? mooring_settings.unload_weight
            : can_load(ship, goods) ? mooring_settings.load_weight : 0)
    }
    return deals
}

function score_of(deals : ShipDeals; dock : Building) : int {
    var score = 0
    for (goods, weight in range(RESOURCES_MAX), deals.weight) {
        if (weight != 0 && dock.dock_accepts(goods)) {
            score += weight
        }
    }
    return score
}

function wants_ship(dock : Building; ship : Figure) : bool {
    for (index in int(Resource.grain)..RESOURCES_MAX) {
        let goods = as_resource(index)
        if (dock.dock_accepts(index) && (can_unload(ship, goods) || can_load(ship, goods))) {
            return true
        }
    }
    return false
}

function gives_to_docks(yard : Building; network : int) : bool {
    return (yard.has_road_access && int(yard.distance_from_entry) > 0 && int(yard.road_network_id) == network
        && yard.serves_docks)
}

function yard_distance(dock : Building) : int {
    var search = StoreSearch()
    if (dock.has_road_access && int(dock.distance_from_entry) > 0) {
        each_building(BuildingType.storage_yard, $(var yard : Building) {
            if (yard.gives_to_docks(int(dock.road_network_id))) {
                search.consider(yard, route_length(dock, yard))
            }
        })
    }
    return search.building_id != 0 ? search.distance : NO_YARD_DISTANCE
}

function is_free_for(var dock : Building; ship : Figure) : bool {
    let holder = int(dock.dock_data().trade_ship)
    return holder == 0 || holder == int(ship.id)
}

function free_dock_by_goods(ship : Figure; above_score : int) : Berth {
    let deals = deals_of(ship)
    var best = Berth()
    each_dock($(var dock : Building) {
        if (dock.num_workers == 0 || !is_free_for(dock, ship)) {
            return
        }
        let score = deals.score_of(dock)
        if (score > above_score && score >= best.score) {
            let place = dock.berth_tile(mooring_settings.mooring)
            best.consider(dock, place, score, yard_distance(dock), ship.tile.distance_to(place))
        }
    })
    return best
}

function queue_by_goods(ship : Figure) : Berth {
    let deals = deals_of(ship)
    var near = Berth()
    var far = Berth()
    each_dock($(var dock : Building) {
        let score = dock.num_workers > 0 ? deals.score_of(dock) : 0
        if (score == 0 || (score < near.score && score < far.score)) {
            return
        }
        let to_yard = yard_distance(dock)
        let queue = dock.berth_tile(mooring_settings.queue)
        if (!queue.has_figure) {
            near.consider(dock, queue, score, to_yard, ship.tile.distance_to(queue))
        }
        let far_queue = dock.berth_tile(mooring_settings.far_queue)
        if (!far_queue.has_figure) {
            far.consider(dock, far_queue, score, to_yard, ship.tile.distance_to(far_queue))
        }
    })
    return near.dock_id != 0 ? near : far
}

function staffed_piers() : int[OG_PIERS] {
    var piers : int[OG_PIERS]
    var count = 0
    each_dock($(var dock : Building) {
        if (count < OG_PIERS) {
            piers[count] = dock.num_workers > 0 ? int(dock.id) : 0
            count++
        }
    })
    return piers
}

function next_free_pier(ship : Figure) : Berth {
    let piers = staffed_piers()
    let first = int(ship.trade_ship_data().ship_dock_index)
    var chosen = first < OG_PIERS ? piers[OG_PIERS - 1] : 0
    for (index in first..OG_PIERS) {
        if (piers[index] != 0 && is_free_for(get_building(piers[index]), ship)) {
            chosen = piers[index]
            break
        }
    }
    return (chosen == 0 ? Berth()
        : Berth(dock_id = chosen, tile = get_building(chosen).berth_tile(mooring_settings.mooring)))
}

function next_queue_pier(ship : Figure) : Berth {
    let piers = staffed_piers()
    for (tiles_out in fixed_array(mooring_settings.queue, mooring_settings.far_queue)) {
        for (index in int(ship.trade_ship_data().ship_dock_index)..OG_PIERS) {
            if (piers[index] == 0) {
                continue
            }
            let place = get_building(piers[index]).berth_tile(tiles_out)
            if (!place.has_figure) {
                return Berth(dock_id = piers[index], tile = place)
            }
        }
    }
    return Berth()
}

function pier_index(dock_id : int) : int {
    let piers = staffed_piers()
    for (index in 0..OG_PIERS) {
        if (piers[index] == dock_id) {
            return index
        }
    }
    return -1
}

function release_pier(var dock : Building; ship : Figure) {
    var data = dock.dock_data()
    if (data != null && int(data.trade_ship) == int(ship.id)) {
        data.trade_ship = uint16(0)
    }
}

function clear_docker_queue(var dock : Building) {
    var data = dock.dock_data()
    if (data != null) {
        data.queued_docker_id = int16(0)
        data.num_ships = uint8(0)
    }
}

function reserve(ship : Figure; dock_id : int) {
    each_dock($(var dock : Building) {
        var data = dock.dock_data()
        if (int(dock.id) == dock_id) {
            data.trade_ship = uint16(int(ship.id))
        } elif (int(data.trade_ship) == int(ship.id)) {
            data.trade_ship = uint16(0)
        }
    })
}

function sail_to(var ship : Figure; berth : Berth) : bool {
    if (berth.dock_id == 0) {
        return false
    }
    ship.set_destination_building(berth.dock_id)
    ship.set_destination(berth.tile)
    return true
}

function moor_at(var ship : Figure; berth : Berth) : bool {
    if (berth.dock_id != 0) {
        reserve(ship, berth.dock_id)
    }
    return ship.sail_to(berth)
}

function ship_routes_by_goods() : bool {
    return game_feature("gameplay_change_dock_smart_routing")
}

function seek_free_dock(var ship : Figure) : bool {
    return ship.moor_at(ship_routes_by_goods() ? free_dock_by_goods(ship, 0) : next_free_pier(ship))
}

function seek_better_dock(var ship : Figure; dock : Building) : bool {
    return ship.moor_at(free_dock_by_goods(ship, deals_of(ship).score_of(dock)))
}

function seek_dock_queue(var ship : Figure) : bool {
    return ship.sail_to(ship_routes_by_goods() ? queue_by_goods(ship) : next_queue_pier(ship))
}

[script_call]
function ship_to_free_dock(id : int) : int {
    var ship & = unsafe(get_figure(id))
    return ship.seek_free_dock() ? int(ship.destination_building_id) : 0
}

[script_call]
function dock_score_for_ship(dock_id, ship_id : int) : int {
    return deals_of(get_figure(ship_id)).score_of(get_building(dock_id))
}

[script_call]
function dock_yard_distance(dock_id : int) : int {
    return yard_distance(get_building(dock_id))
}
