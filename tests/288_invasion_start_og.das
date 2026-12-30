require tests/invasions

// OG scenario_invasion_start (invasion.c:74): an army looks into the map from the edge where it enters, and a tree at the
// point where it enters calls the invasion off.

function invade_at(tile : int2) : int {
    return start_foreign_army_invasion(ForeignArmy(size = 8, invasion_id = 1, tilex = tile.x, tiley = tile.y))
}

function check_orientation(tile : int2; want : int; what : string) {
    test_reload_city_session()
    check(invade_at(tile) > 0, "an army at {what}")
    check_equal(int(get_formation(enemy_formation_ids()[0]).orientation), want, "where the army at {what} looks")
}

[export]
function run_test() {
    test_ensure_city_session()
    let center = map_center()
    check_orientation(int2(0, center.y), DIR_BOTTOM_RIGHT, "the left edge")
    check_orientation(int2(center.x, map_size().y - 1), DIR_TOP_RIGHT, "the bottom edge")

    test_reload_city_session()
    let blocked = int2(2, center.y)
    map_terrain_add(blocked, TERRAIN_TREE)
    check_equal(invade_at(blocked), 0, "an invasion on a tree")
    check_equal(length(enemy_formation_ids()), 0, "enemy formations")
}
