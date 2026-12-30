module services shared public

require tests/integral_test public

let COVERED = 96
let MARSH_RADIUS = 4

struct Service {
    kind : BuildingType
    walker : FigureType
    staff : int
}

function place_service(service : Service) : int {
    let id = test_building_place(service.kind)
    check_building_placed(id, service.kind)
    let size = building_static_building_size(service.kind)
    for (x in range(size + 2)) {
        map_terrain_add(building_tile(id) + int2(x, size), TERRAIN_ROAD)
    }
    test_update_road_network()
    test_check_kingdome_access()
    test_building_set_workers(id, service.staff)
    building_at(id).has_road_access = true
    building_at(id).figure_spawn_delay = 0
    return id
}

function walkers_after_day(service : Service; id : int) : int {
    test_building_call(id, "spawn_figure")
    return test_count_figures(service.walker)
}

function check_spawn_delay(service : Service; id, days : int) {
    let walkers = test_count_figures(service.walker)
    for (day in range(1, days + 1)) {
        check_equal(service.walkers_after_day(id), walkers, "{service.walker} on day {day}")
    }
    check_equal(service.walkers_after_day(id), walkers + 1, "{service.walker} on day {days + 1}")
    check_equal(building_at(id).figure_spawn_delay, 0, "the days after {service.walker} has left")
}

function check_paid_on_spawn(service : Service; id : int; goods : Resource; cost : int) {
    for (day in range(10)) {
        check_equal(service.walkers_after_day(id), 0, "{service.walker} without {goods} on day {day}")
    }
    check_equal(building_at(id).figure_spawn_delay, 10, "the days counted without {goods}")
    add_goods(id, goods, 2 * cost)
    check_equal(service.walkers_after_day(id), 1, "{service.walker} with {goods}")
    check_equal(building_at(id).stored_resource(goods), cost, "{goods} after {service.walker} has left")
    check_equal(building_at(id).figure_spawn_delay, 0, "the days after {service.walker} has left")
}

function goods_for_walker(id : int; goods : Resource) : int {
    test_building_set_figure_slot(id, int(BuildingSlot.service), 0)
    building_at(id).figure_spawn_delay = 100
    add_goods(id, goods, 100)
    let stored = building_at(id).stored_resource(goods)
    test_building_call(id, "spawn_figure")
    return stored - building_at(id).stored_resource(goods)
}

function check_goods_by_difficulty(id : int; goods : Resource; costs : int[5]; what : string) {
    let level = difficulty_level()
    for (cost, difficulty in costs, count()) {
        set_difficulty(difficulty)
        check_equal(goods_for_walker(id, goods), cost, "{goods} {what} at difficulty {difficulty}")
    }
    set_difficulty(level)
}

function check_goods_discount(id : int; goods : Resource; temple : BuildingType; upgrade : int; costs, less : int[5]) {
    let complex = test_building_place(temple)
    check_building_placed(complex, temple)
    check_equal(city_temple_complex_id(int(temple)), complex, "the complex of the city")
    check_goods_by_difficulty(id, goods, costs, "without the upgrade of the complex")
    set_building_property(complex, "temple_complex_upgrades", upgrade)
    check_goods_by_difficulty(id, goods, less, "with the upgrade of the complex")
}

function coverage_of(house : int; field : string) : int {
    return test_building_property_int(house, field)
}

struct ServedHouses {
    lived : int
    empty : int
    walker : int
}

function check_coverage(service : Service; home : int; field : string; coverage : int) : ServedHouses {
    let center = map_center()
    let lived = create_building(BuildingType.house_crude_hut, center)
    let empty = create_building(BuildingType.house_crude_hut, center + int2(1, 0))
    check(test_house_set_population(lived, 10) > 0, "people in the house")
    set_building_property(lived, field, coverage)
    let walker = create_figure(service.walker, center + int2(0, 1))
    test_figure_set_home(walker, home)
    check_equal(test_figure_provide_service(walker), 1, "served house tiles")
    check_equal(coverage_of(lived, field), COVERED, "{field} of the inhabited house")
    check_equal(coverage_of(empty, field), 0, "{field} of the empty house")
    return ServedHouses(lived = lived, empty = empty, walker = walker)
}

function create_hut_in_marsh(tile : int2; field : string; coverage : int) : int {
    let hut = create_building(BuildingType.house_crude_hut, tile)
    for (i in range(-MARSH_RADIUS, MARSH_RADIUS + 1)) {
        for (side in fixed_array(-MARSH_RADIUS, MARSH_RADIUS)) {
            map_terrain_add(tile + int2(i, side), TERRAIN_MARSHLAND)
            map_terrain_add(tile + int2(side, i), TERRAIN_MARSHLAND)
        }
    }
    set_building_property(hut, field, coverage)
    return hut
}

function malaria_of(house : int) : int {
    return test_building_property_int(house, "malaria_risk")
}

let ZOO = Service(kind = BuildingType.zoo, walker = FigureType.zookeeper, staff = 30)

enum KeeperAction {
    created = 0
    going_to_zoo = 2
    roaming = 4
    returning = 5
}

function open_zoo() : int {
    test_reload_city_session()
    test_set_treasury(100000)
    allow_building(ZOO.kind)
    for (feed in fixed_array(Resource.straw, Resource.gamemeat)) {
        city_resource_set_produce(int(feed), true)
    }
    return place_service(ZOO)
}

function send_zookeeper(zoo : int) : int {
    city_remove_figures(int(ZOO.walker))
    test_figures_update()
    add_goods(zoo, Resource.straw, 200)
    add_goods(zoo, Resource.gamemeat, 200)
    building_at(zoo).figure_spawn_delay = 0
    for (_ in range(300)) {
        if (ZOO.walkers_after_day(zoo) != 0) {
            break
        }
    }
    let keeper = test_building_figure_id(zoo, int(BuildingSlot.service))
    check_equal(figure_get_type(keeper), int(ZOO.walker), "the walker of the zoo")
    return keeper
}
