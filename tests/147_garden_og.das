require tests/land

let GARDENS = BuildingType.gardens
let SMALL_LOOKS = 3
let BIG_LOOK = 7

function count_gardens(low, high : int2) : int {
    var gardens = 0
    for (tile in tile_box(low, high)) {
        gardens += map_terrain_is(tile, TERRAIN_GARDEN) ? 1 : 0
    }
    return gardens
}

function check_near_floodplain(flood : int2) {
    let beside = flood + int2(1, 0)
    map_terrain_add(flood, TERRAIN_FLOODPLAIN)
    drag_build(GARDENS, flood, beside)
    check(!map_terrain_is(flood, TERRAIN_GARDEN), "no garden on the floodplain")
    check(map_terrain_is(beside, TERRAIN_GARDEN), "a garden beside the floodplain")
}

function check_prey_point(low, high : int2) {
    test_set_scenario_prey_point(0, high.x, high.y)
    drag_build(GARDENS, low, high)
    test_clear_scenario_prey_points()
    check_equal(count_gardens(low, high), 0, "gardens in an area with a prey point")
    drag_build(GARDENS, low, high)
    check_equal(count_gardens(low, high), 10, "gardens in the same area without the point")
}

function check_images(lone, bed : int2) {
    drag_build(GARDENS, lone, lone)
    drag_build(GARDENS, bed, bed + int2(2))
    check_equal(count_gardens(lone, lone), 1, "the lone garden")
    check_equal(count_gardens(bed, bed + int2(2)), 9, "gardens of the bed")
    let base = building_static_base_img(GARDENS)
    if (base > 0) {
        let look = map_image_at(lone) - base
        check(look >= 0 && look <= SMALL_LOOKS, "the look of the lone garden, got {look}")
        var big = 0
        for (tile in tile_box(bed, bed + int2(2))) {
            big += map_image_at(tile) == base + BIG_LOOK ? 1 : 0
        }
        check(big > 0, "the bed shows the large garden")
    }
}

[export]
function run_test() {
    start_city(100000)
    test_clear_scenario_herd_points()
    test_clear_scenario_prey_points()
    let center = map_center()
    for (tile in tile_box(center - int2(8), center + int2(8))) {
        map_terrain_remove(tile, TERRAIN_ALL)
        map_image_set(tile, 0)
    }
    check_near_floodplain(center - int2(6))
    check_prey_point(center - int2(6, 3), center - int2(2))
    check_images(center + int2(1), center + int2(4))
}
