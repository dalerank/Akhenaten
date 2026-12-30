module stores

struct StoreConfig {
    small_load : int = 200
    double_load : int = 400
    og_big_load : int = 100
    og_load : int = 400
    poor_stock : int = 400
    load : int = 100
    bonus_per_load : int = 4
}

let store_settings = StoreConfig()
let foods = fixed_array(Resource.grain, Resource.meat, Resource.lettuce, Resource.chickpeas, Resource.pomegranates,
    Resource.figs, Resource.fish, Resource.gamemeat)
let food_stores = fixed_array(BuildingType.granary, BuildingType.storage_yard)

function as_resource(value : int) : Resource {
    return unsafe(reinterpret<Resource>(value))
}

function fetch_load(resource : Resource) : int {
    if (game_feature("gameplay_og_warehouseman")) {
        let big = resource.needs_big_cart || resource == Resource.weapons || resource == Resource.chariots
        return big ? store_settings.og_big_load : store_settings.og_load
    }
    return game_feature("gameplay_change_granaries_get_double") ? store_settings.double_load : store_settings.small_load
}

struct Shipment {
    resource : Resource
    from : Tile
    network : int
    entry_distance : int
    understaffed : int
}

function to_consumer(s : Shipment; kind : BuildingType) : int {
    return nearest_consumer(kind, s.resource, s.from, s.network, s.entry_distance)
}

function to_workshop(s : Shipment; with_room : bool) : int {
    return nearest_workshop(s.resource, s.from, s.network, s.entry_distance, with_room)
}

function to_granary(var s : Shipment; even_stockpiled : bool) : int {
    return nearest_granary(s.resource, s.from, s.network, s.entry_distance, even_stockpiled, s.understaffed)
}

function to_reluctant_granary(s : Shipment) : int {
    return nearest_reluctant_granary(s.resource, s.from, s.network, s.entry_distance)
}

function to_yard(var s : Shipment) : int {
    return nearest_yard_room(s.resource, s.from, s.network, s.entry_distance, s.understaffed)
}

struct StoreSearch {
    distance : int
    building_id : int
}

function consider(var search : StoreSearch; store : Building; distance : int) {
    let id = int(store.id)
    if (search.building_id == 0 || distance < search.distance || (distance == search.distance && id < search.building_id)) {
        search.distance = distance
        search.building_id = id
    }
}

function entry_detour(from, to : Building) : int {
    let entry_distance = int(from.distance_from_entry)
    return entry_distance == -1 ? 0 : abs(entry_distance - int(to.distance_from_entry))
}

function route_length(from, to : Building) : int {
    return entry_detour(from, to) + from.tile.distance_to(to.tile)
}

function most_food_to_fetch(var home, store : Building) : int {
    var most = 0
    for (food in foods) {
        if (home.is_getting(food) && !store.is_ordered_to_get(food)) {
            most = max(most, store.stock(food))
        }
    }
    return most
}

function consider_food(var search : StoreSearch; var home, store : Building) {
    let most = most_food_to_fetch(home, store)
    if (most > 0) {
        let length = route_length(home, store)
        search.consider(store, most <= store_settings.poor_stock ? 2 * length : length)
    }
}

function granary_food_source(var granary : Building) : int {
    let any_road = game_feature("gameplay_change_getting_granaries_go_offroad")
    var search = StoreSearch()
    for (kind in food_stores) {
        each_building(kind, $(var store : Building) {
            if (store.id != granary.id && (any_road || store.road_network_id == granary.road_network_id)) {
                consider_food(search, granary, store)
            }
        })
        if (search.building_id != 0) {
            break
        }
    }
    return search.building_id
}

function mill_food_source(var mill : Building) : int {
    let any_road = game_feature("gameplay_change_getting_granaries_go_offroad")
    var search = StoreSearch()
    for (kind in food_stores) {
        each_building(kind, $(var store : Building) {
            if (any_road || (kind == BuildingType.granary ? store.touches_network(int(mill.road_network_id))
                    : store.road_network_id == mill.road_network_id)) {
                consider_food(search, mill, store)
            }
        })
    }
    return search.building_id
}

function food_source(var home : Building) : int {
    if (home.empties_all) {
        return 0
    }
    return home.building_type == BuildingType.food_mill ? mill_food_source(home) : granary_food_source(home)
}

function goods_source(var yard : Building; resource : Resource) : int {
    var search = StoreSearch()
    each_building(BuildingType.storage_yard, $(var store : Building) {
        let amount = store.stock(resource)
        if (store.id != yard.id && amount > 0 && !store.is_ordered_to_get(resource)) {
            let bonus = store_settings.bonus_per_load * (amount / store_settings.load)
            search.consider(store, route_length(yard, store) - bonus)
        }
    })
    return search.building_id
}

[script_call]
function store_food_source(id : int) : int {
    return food_source(get_building(id))
}
