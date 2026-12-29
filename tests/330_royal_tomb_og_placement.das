require tests/tombs

let SMALL = BuildingType.small_royal_tomb
let MEDIUM = BuildingType.medium_royal_tomb
let GRAND = BuildingType.grand_royal_tomb
let SECOND_SITE = int2(80, 40)
let MEDIUM_ENTRANCE = int2(7, 3)
let SMALL_ENTRANCE_PART = 166

[export]
function run_test() {
    start_monument_city()
    check(!tomb_fits(SMALL, TOMB_SITE), "clear land is no site")
    for (y in range(-12, 13)) {
        for (x in range(-8, 9)) {
            map_terrain_add(TOMB_SITE + int2(x, y), TERRAIN_ELEVATION)
        }
    }
    check(!tomb_fits(SMALL, TOMB_SITE), "a hill is no site")
    prepare_tomb_site(SMALL, TOMB_SITE)
    check(tomb_fits(SMALL, TOMB_SITE), "the prepared site")

    let tomb = place_royal_tomb(SMALL, TOMB_SITE, 167)
    let parts <- monument_parts(tomb)
    check_equal(building_tile(parts[0]), TOMB_SITE + int2(3, -7), "the tile of the first part")
    check_equal(building_tile(parts[SMALL_ENTRANCE_PART]), TOMB_SITE + int2(5, -6), "the tile of the entrance")
    prepare_tomb_site(SMALL, SECOND_SITE)
    check(tomb_fits(SMALL, SECOND_SITE), "the second site")
    check_equal(test_building_place(SMALL, SECOND_SITE), 0, "a second small tomb")

    prepare_tomb_site(MEDIUM, SECOND_SITE)
    check(tomb_fits(MEDIUM, SECOND_SITE), "the site of a medium tomb")
    for (side in fixed_array(int2(0, -1), int2(0, 1), int2(-1, 0), int2(1, 0))) {
        map_terrain_add(SECOND_SITE + MEDIUM_ENTRANCE + side, TERRAIN_ROCK)
    }
    check(!tomb_fits(MEDIUM, SECOND_SITE), "a walled in entrance")

    let grand = place_royal_tomb(GRAND, int2(120, 60), 513)
    check_equal(test_royal_tomb_chambers(grand), 31, "the chambers of a grand tomb")
}
