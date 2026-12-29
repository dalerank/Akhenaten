require tests/integral_test

// OG building_state.c building_count_update: a building counts as active (god and education coverage, warnings)
// only while it works. Temples and scribal schools need workers; a shrine needs a road one or two tiles away
// on an axis (map_has_road_access_nearby); a working pavilion is also an active booth and bandstand.

let TEMPLE = BuildingType.temple_osiris
let SCHOOL = BuildingType.scribal_school
let SHRINE = BuildingType.shrine_ra
let PAVILION = BuildingType.pavillion

function check_active(kind : BuildingType; want : int; what : string) {
    test_city_buildings_update_counters()
    check_equal(city_count_active_buildings(int(kind)), want, "active {kind}, {what}")
}

function check_total(kind : BuildingType; want : int) {
    test_city_buildings_update_counters()
    check_equal(city_count_total_buildings(int(kind)), want, "all {kind}")
}

function place(kind : BuildingType) : int {
    let id = test_building_place(kind)
    check_building_placed(id, kind)
    return id
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(100000)

    let temple = place(TEMPLE)
    test_set_god_status(God.god_osiris, 1)
    test_building_set_workers(temple, 0)
    check_total(TEMPLE, 1)
    check_active(TEMPLE, 0, "no workers")
    check_equal(test_god_coverage_total(God.god_osiris), 0, "the coverage of an idle temple")
    test_building_set_workers(temple, 8)
    check_active(TEMPLE, 1, "with workers")
    check_equal(test_god_coverage_total(God.god_osiris), 750, "the coverage of a working temple")

    let school = place(SCHOOL)
    test_building_set_workers(school, 0)
    check_active(SCHOOL, 0, "no workers")
    test_building_set_workers(school, 10)
    check_active(SCHOOL, 1, "with workers")

    let tile = building_tile(place(SHRINE))
    for (offset in fixed_array(int2(0, -1), int2(1, 0), int2(0, 1), int2(-1, 0), int2(0, -2), int2(2, 0), int2(0, 2),
        int2(-2, 0), int2(1, 1), int2(3, 0))) {
        map_terrain_remove(tile + offset, TERRAIN_ROAD)
    }
    check_total(SHRINE, 1)
    check_active(SHRINE, 0, "no road")
    map_terrain_add(tile + int2(3, 0), TERRAIN_ROAD)
    check_active(SHRINE, 0, "a road three tiles away")
    map_terrain_add(tile + int2(1, 1), TERRAIN_ROAD)
    check_active(SHRINE, 0, "a diagonal road")
    map_terrain_add(tile + int2(2, 0), TERRAIN_ROAD)
    check_active(SHRINE, 1, "a road two tiles away on an axis")

    let pavilion = create_building(PAVILION)
    for (workers, want in fixed_array(0, 20), fixed_array(0, 1)) {
        test_building_set_workers(pavilion, workers)
        for (kind in fixed_array(BuildingType.booth, BuildingType.bandstand, PAVILION)) {
            check_active(kind, want, "a pavilion with {workers} workers")
        }
    }
    check_total(BuildingType.booth, 0)
}
