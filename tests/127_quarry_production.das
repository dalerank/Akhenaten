require tests/industry

let WORKERS = 8
let DAYS = 8

struct Quarry {
    kind : BuildingType
    stone : Resource
    offset : int2
    id : int
    deposit : int
}

let QUARRIES = fixed_array(
    Quarry(kind = BuildingType.sandstone_quarry, stone = Resource.sandstone),
    Quarry(kind = BuildingType.stone_quarry, stone = Resource.stone, offset = int2(8, 0)),
    Quarry(kind = BuildingType.limestone_quarry, stone = Resource.limestone, offset = int2(0, 8)),
    Quarry(kind = BuildingType.granite_quarry, stone = Resource.granite, offset = int2(8, 8)))

function deposit_at(stone : Resource; tile : int2) : int {
    if (stone == Resource.sandstone) {
        return map_get_sandstone(tile)
    }
    if (stone == Resource.stone) {
        return map_get_stone(tile)
    }
    return stone == Resource.limestone ? map_get_limestone(tile) : map_get_granite(tile)
}

function deposit_under(quarry : Quarry) : int {
    var sum = 0
    let corner = map_center() + quarry.offset
    for (tile in tile_box(corner, corner + int2(1))) {
        sum += deposit_at(quarry.stone, tile)
    }
    return sum
}

[export]
function run_test() {
    set_feature("gameplay_change_industry_remake_rates", false)
    start_city()
    var quarries = QUARRIES
    for (quarry in quarries) {
        add_rocks(map_center() + quarry.offset)
    }
    test_map_quarry_deposits_init()
    for (quarry in quarries) {
        quarry.id = place_checked(quarry.kind, map_center() + quarry.offset)
        check_equal(building_at(quarry.id).output_resource, quarry.stone, "the output of {quarry.kind}")
        test_building_set_workers(quarry.id, WORKERS)
        test_building_set_houses_covered(quarry.id, 100)
        test_building_update_day(quarry.id)
        check_equal(building_industry_progress(quarry.id), 0, "progress of {quarry.kind} before the first day")
        quarry.deposit = deposit_under(quarry)
        check(quarry.deposit > 0, "a deposit under {quarry.kind}")
    }
    for (_ in range(DAYS)) {
        test_city_industry_update_production()
    }
    for (quarry in quarries) {
        check_equal(building_industry_progress(quarry.id), WORKERS * DAYS, "progress of {quarry.kind}")
        check_equal(deposit_under(quarry), quarry.deposit - WORKERS * DAYS, "the deposit left under {quarry.kind}")
    }
}
