require tests/land

let MARGIN = 3
let GRID = 228

function is_in_building_area(tile : int2) : bool {
    let size = map_size()
    if (tile.x < MARGIN || tile.y < MARGIN || tile.x >= size.x - MARGIN || tile.y >= size.y - MARGIN) {
        return false
    }
    let low = (int2(GRID) - size) / 2
    let high = low + size - int2(1)
    let middle = (low + high) / 2
    let at = tile + low
    if (at.x <= middle.x) {
        return at.y <= middle.y ? at.x + at.y - MARGIN >= low.x + middle.y : at.x - at.y - MARGIN >= middle.x - high.y
    }
    return at.y <= middle.y ? at.x - at.y + MARGIN <= high.x - middle.y : at.x + at.y + MARGIN <= high.x + 1 + middle.y
}

function fits(tile : int2; size : int) : bool {
    for (part in tile_box(tile, tile + int2(size - 1))) {
        if (!is_in_building_area(part)) {
            return false
        }
    }
    return true
}

function first_site(low, high : int2; size : int) : int2 {
    for (tile in tile_box(low, high)) {
        if (fits(tile, size)) {
            return tile
        }
    }
    return int2(-1)
}

function check_edge(kind : BuildingType; size : int; site : int2) {
    check_equal(building_static_building_size(kind), size, "the size of {kind}")
    if (!check(site.x >= 0, "a site for {kind} at the edge")) {
        return
    }
    var outside = 0
    for (step in fixed_array(int2(0, -1), int2(-1, 0), int2(1, 0))) {
        if (!fits(site + step, size)) {
            outside++
            check_not_equal(test_placement(kind, site + step), CAN_PLACE, "{kind} outside of the edge at {site + step}")
        }
    }
    check(outside > 0, "{site} is at the edge")
    check_building_placed(test_building_place(kind, site), kind)
}

[export]
function run_test() {
    start_city(100000)
    let tip = first_site(int2(0), map_size() - int2(1), 2)
    for (tile in tile_box(int2(tip.x - 6, 0), tip + int2(7, 4))) {
        map_terrain_remove(tile, TERRAIN_ALL)
    }
    check_edge(BuildingType.work_camp, 2, tip)
    check_edge(BuildingType.small_statue, 1, first_site(int2(tip.x + 4, 0), tip + int2(4, 4), 1))
}
