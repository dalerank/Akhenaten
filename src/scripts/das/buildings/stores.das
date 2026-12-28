module stores

struct StoreConfig {
    small_load : int = 200
    double_load : int = 400
    og_big_load : int = 100
    og_load : int = 400
}

let store_settings = StoreConfig()
let foods = fixed_array(Resource.grain, Resource.meat, Resource.lettuce, Resource.chickpeas, Resource.pomegranates,
    Resource.figs, Resource.fish, Resource.gamemeat)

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

[script_call]
function cart_fetch_load(resource : int) : int {
    return fetch_load(as_resource(resource))
}

struct Shipment {
    resource : Resource
    from : Tile
    network : int
    entry_distance : int
}

function to_consumer(s : Shipment; kind : BuildingType) : int {
    return nearest_consumer(kind, s.resource, s.from, s.network, s.entry_distance)
}

function to_workshop(s : Shipment; with_room : bool) : int {
    return nearest_workshop(s.resource, s.from, s.network, s.entry_distance, with_room)
}

function to_granary(s : Shipment; even_stockpiled : bool) : int {
    return nearest_granary(s.resource, s.from, s.network, s.entry_distance, even_stockpiled)
}

function to_reluctant_granary(s : Shipment) : int {
    return nearest_reluctant_granary(s.resource, s.from, s.network, s.entry_distance)
}

function to_yard(s : Shipment) : int {
    return nearest_yard_room(s.resource, s.from, s.network, s.entry_distance)
}
