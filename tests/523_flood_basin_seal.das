require tests/land

let POCKET = int2(8, 8)
let SPUR = int2(10, 24)
let MEADOW_LOW = int2(14, 14)

function check_open(tile : int2; what : string) {
    check_equal(map_basin_id_at(tile), 0, "the basin {what}")
}

function check_sealed(tile : int2; what : string) {
    check(map_basin_is_sealed_at(tile), "the basin is sealed {what}")
}

function check_dikes_make_basin(low, high : int2) {
    let interior <- tile_box(low + int2(1), high - int2(1))
    set_feature(FLOOD_BASINS, false)
    check(!build_menu_enabled(BuildingType.dike), "dikes in the menu without basins")
    add_dikes(low, high)
    map_basin_rebuild()
    for (tile in interior) {
        check_open(tile, "at {tile} without basins")
    }
    check_equal(map_basin_count(), 0, "basins without basins")

    set_feature(FLOOD_BASINS, true)
    map_basin_rebuild()
    let basin = map_basin_id_at(map_center())
    check_not_equal(basin, 0, "the basin inside of the dikes")
    for (tile in interior) {
        check_equal(map_basin_id_at(tile), basin, "the basin at {tile}")
    }
    check_sealed(map_center(), "inside of the dikes")
    check_equal(map_basin_area(basin), length(interior), "the area of the basin")
    check_open(low - int2(2), "outside of the dikes")
}

function check_natural_pocket(low : int2) {
    test_prepare_terrain_patch(POCKET, 4, TERRAIN_FLOODPLAIN)
    map_terrain_add(POCKET - int2(3, 0), TERRAIN_DIKE)
    map_basin_rebuild()
    check_open(POCKET, "in a pocket without dikes")
    check_sealed(map_center(), "beside a pocket")
    let basin = map_basin_id_at(map_center())
    check_equal(map_basin_adjacent_id(low), basin, "the basin beside the corner of the dikes")
    check_equal(map_basin_adjacent_id(low + int2(1, 0)), basin, "the basin beside the edge of the dikes")
}

function check_long_spur() {
    for (tile in tile_box(SPUR, SPUR + int2(2))) {
        map_terrain_add(tile, TERRAIN_FLOODPLAIN)
    }
    for (tile in tile_box(SPUR + int2(3, 1), SPUR + int2(10, 1))) {
        map_terrain_add(tile, TERRAIN_DIKE)
    }
    map_terrain_add(SPUR + int2(11, 1), TERRAIN_FLOODPLAIN)
    map_basin_rebuild()
    check_open(SPUR + int2(1), "at a long spur of dikes")
    check_sealed(map_center(), "beside a spur")
}

function check_dikes_on_meadow() {
    let high = MEADOW_LOW + int2(5)
    for (tile in tile_box(MEADOW_LOW + int2(1), high - int2(1))) {
        map_terrain_add(tile, TERRAIN_FLOODPLAIN)
    }
    map_terrain_add(MEADOW_LOW + int2(-1, 2), TERRAIN_FLOODPLAIN)
    map_terrain_add(MEADOW_LOW + int2(-1, 3), TERRAIN_FLOODPLAIN)
    add_dikes(MEADOW_LOW, high)
    map_basin_rebuild()
    check_sealed(MEADOW_LOW + int2(2), "inside of dikes on dry land")
    check_sealed(map_center(), "beside dikes on dry land")
}

[export]
function run_test() {
    start_city()
    let low = map_center() - int2(3)
    test_prepare_terrain_patch(map_center(), 22, TERRAIN_FLOODPLAIN)
    check_dikes_make_basin(low, map_center() + int2(2))
    check_natural_pocket(low)
    check_long_spur()
    check_dikes_on_meadow()

    let breach = low + int2(1, 0)
    drag_build(BuildingType.clear_land, breach, breach)
    check(!map_terrain_is(breach, TERRAIN_DIKE), "the dike at the breach is gone")
    check_open(map_center(), "with a breach")
}
