module frogs shared public

require tests/integral_test public

let HOUSE_SLOT = int(BuildingSlot.immigrant)

struct FrogSite {
    house : int
    tile : int2
    water : int2
}

function build_road(tile : int2) : bool {
    if (!test_planner_enter_build_mode(BuildingType.road)) {
        return false
    }
    map_routing_calculate_distances_for_building(int(RoutedMode.road), tile)
    city_planner_update(tile.x, tile.y)
    construct(tile, tile)
    test_planner_exit_build_mode()
    return map_terrain_is(tile, TERRAIN_ROAD)
}

function build_hut(tile : int2) : int {
    test_building_place(BuildingType.house_crude_hut, tile)
    let house = building_at(tile.x, tile.y)
    return house != 0 && building_type(house) == int(BuildingType.house_crude_hut) ? house : 0
}

function dig_pond(tile : int2; walled : bool) : int2 {
    if (!walled) {
        map_terrain_add(tile + int2(0, 3), TERRAIN_WATER)
        map_terrain_add(tile + int2(0, 4), TERRAIN_WATER)
        return tile + int2(0, 3)
    }
    let pond = tile + int2(0, 4)
    test_prepare_terrain_patch(pond, 3, TERRAIN_ROCK)
    map_terrain_remove(pond, TERRAIN_ROCK)
    map_terrain_add(pond, TERRAIN_WATER)
    return pond
}

function build_frog_sites(count : int; walled : bool = false) : array<FrogSite> {
    var sites : array<FrogSite>
    for (i in range(16)) {
        let tile = map_center() + int2(-12 + i % 4 * 6, -12 + i / 4 * 7)
        if (length(sites) < count && build_road(tile + int2(0, 1))) {
            let house = build_hut(tile)
            if (house != 0) {
                sites.push(FrogSite(house = house, tile = tile, water = dig_pond(tile, walled)))
            }
        }
    }
    test_map_routing_update_land()
    test_map_routing_update_water()
    check_equal(length(sites), count, "huts with a road and a pond")
    return <- sites
}

function start_frog_city() {
    test_reload_city_session()
    test_set_treasury(500000)
    city_remove_figures(int(FigureType.frog))
}

function create_frog(site : FrogSite) : int {
    let frog = test_frog_create_at(site.house, site.water.x, site.water.y)
    check(frog != 0, "a frog leaves the pond")
    return frog
}

function house_population(house : int) : int {
    return test_building_property_int(house, "population")
}

function house_frog_days(house : int) : int {
    return test_building_property_int(house, "frog_infest_days")
}
