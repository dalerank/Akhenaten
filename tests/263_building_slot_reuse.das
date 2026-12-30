require tests/industry

let KIND = BuildingType.pottery_workshop

function check_slot(id, road, workers, clay : int; what : string) {
    check_equal(test_building_road_access_tile(id), road, "the road tile {what}")
    check_equal(building_at(id).num_workers, workers, "workers {what}")
    check_equal(building_at(id).stored_resource(Resource.clay), clay, "clay {what}")
}

function check_reuse(tile : int2; is_deleted : bool) {
    let old = create_building(KIND, tile)
    test_building_force_road_access(old)
    building_at(old).num_workers = 7
    building_at(old).store_resource(Resource.clay, 300)
    check_slot(old, test_grid_offset_xy(tile.x, tile.y), 7, 300, "before the slot is freed")
    check_equal(test_building_release_slot(old, is_deleted ? 1 : 0), 1, "the slot is freed, deleted {is_deleted}")
    check_equal(create_building(KIND, tile + int2(4, 0)), old, "the slot of the next building")
    check_slot(old, -1, 0, 0, "in the used slot, deleted {is_deleted}")
}

[export]
function run_test() {
    start_city()
    let corner = map_center() - int2(10, 0)
    check_reuse(corner, false)
    check_reuse(corner + int2(0, 6), true)
}
