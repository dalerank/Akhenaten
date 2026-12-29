require tests/monuments

[export]
function run_test() {
    test_reload_city_session("data/maps/m_043_abu_simbel.map")
    let size = map_size()
    var rock = 0
    var sites : array<int2>
    for (y in range(size.y)) {
        for (x in range(size.x)) {
            rock += map_terrain_is(int2(x, y), TERRAIN_ROCK_NEAR_MONUMENT) ? 1 : 0
            if (test_abu_simbel_site_fits(x, y) != 0) {
                sites.push(int2(x, y))
            }
        }
    }
    check(rock > 0, "the map of the mission has monument rock")
    if (check(!empty(sites), "a site for Abu Simbel")) {
        place_monument(BuildingType.abu_simbel, sites[0], ABU_SIMBEL_PARTS)
    }
}
