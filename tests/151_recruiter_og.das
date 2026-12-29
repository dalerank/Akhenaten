require tests/military

// OG building_barracks_create_soldier: charioteers go before infantry and infantry before archers, a recruit takes 100
// chariots or weapons (archers nothing), legions away or on a ship get none, and without an academy a recruit brings the
// legion's experience down. The Enhanced feature sends the recruit to the nearest fort.

let NEAREST_FORT = "gameplay_change_recruit_nearest_fort"

struct FortCost {
    fort : BuildingType
    cost : int[5]
}

let FORT_COSTS = fixed_array(
    FortCost(fort = BuildingType.fort_charioteers, cost = fixed_array(500, 800, 1000, 1200, 1500)),
    FortCost(fort = BuildingType.fort_archers, cost = fixed_array(200, 800, 1000, 1200, 1500)),
    FortCost(fort = BuildingType.fort_infantry, cost = fixed_array(200, 800, 1000, 1200, 1500))
)

function distance(a, b : int) : int {
    let way = building_tile(a) - building_tile(b)
    return max(abs(way.x), abs(way.y))
}

[export]
function run_test() {
    check(!game_feature_default_bool(NEAREST_FORT), "the nearest fort is off by default")
    set_feature(NEAREST_FORT, false)
    for (row in FORT_COSTS) {
        for (cost, difficulty in row.cost, count()) {
            check_equal(test_building_dcy(row.fort, "cost", difficulty), cost, "the cost of {row.fort} at {difficulty}")
        }
    }

    test_reload_city_session()
    test_set_treasury(100000)
    let recruiter = place_military(BuildingType.recruiter)
    let archers_fort = place_fort(BuildingType.fort_archers)
    let infantry_fort = place_fort(BuildingType.fort_infantry)
    let chariots_fort = place_fort(BuildingType.fort_charioteers)
    for (fort in fixed_array(archers_fort, infantry_fort, chariots_fort)) {
        test_fort_update_recruit_status(fort)
    }
    let archers = formation_of(archers_fort)
    let infantry = formation_of(infantry_fort)
    let chariots = formation_of(chariots_fort)

    check_equal(batalion_for_recruit(recruiter), archers, "the legion without any stock")
    building_at(recruiter).consume_resource(Resource.weapons, -200)
    check_equal(batalion_for_recruit(recruiter), infantry, "the legion with weapons")
    building_at(recruiter).consume_resource(Resource.chariots, -100)
    check_equal(batalion_for_recruit(recruiter), chariots, "the legion with chariots")

    check(recruit_soldier(recruiter), "a charioteer is recruited")
    check_equal(building_at(recruiter).stored_resource(Resource.chariots), 0, "chariots after the charioteer")
    check_equal(building_at(recruiter).stored_resource(Resource.weapons), 200, "weapons after the charioteer")

    building_at(recruiter).consume_resource(Resource.chariots, -100)
    get_formation(chariots).in_distant_battle = uint8(1)
    check_equal(batalion_for_recruit(recruiter), infantry, "the legion while the charioteers are away")
    get_formation(chariots).in_distant_battle = uint8(0)
    building_at(recruiter).consume_resource(Resource.chariots, 100)
    get_formation(infantry).ship_figure_id = int16(1)
    check_equal(batalion_for_recruit(recruiter), archers, "the legion while the infantry is on a ship")
    get_formation(infantry).ship_figure_id = int16(0)

    get_formation(infantry).experience = uint16(40)
    check_equal(batalion_for_recruit(recruiter), infantry, "the legion when the infantry is back")
    check(recruit_soldier(recruiter), "an infantryman is recruited")
    check_equal(int(get_formation(infantry).experience), 20, "the experience of the infantry")

    set_feature(NEAREST_FORT, true)
    let infantry_nearer = distance(recruiter, infantry_fort) < distance(recruiter, archers_fort)
    check_equal(batalion_for_recruit(recruiter), infantry_nearer ? infantry : archers, "the legion of the nearest fort")
}
