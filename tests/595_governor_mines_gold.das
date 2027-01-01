require tests/governors

let MISSION = 6
let CITY = int2(45, 43)
let GOLD_FUNDS = 7000

function working_mines() : int {
    var mines = 0
    for (mine in buildings_of(BuildingType.gold_mine)) {
        mines += building_at(mine).num_workers > 0 ? 1 : 0
    }
    return mines
}

[export]
function run_test() {
    start_governor(MISSION, CITY)
    check(govern_until(3 * GOVERNOR_YEAR) $ { return working_mines() >= 2; }, "the governor opens more than one gold mine")
    check_equal(length(buildings_of(BuildingType.village_palace)), 1, "the palace that takes the gold")
    check(govern_until(GOVERNOR_YEAR) $ { return finance_this_year().income.gold_delivered > 0; }, "the gold arrives")

    test_set_treasury(100000)
    let mines = length(buildings_of(BuildingType.gold_mine))
    govern(GOVERNOR_YEAR / 2)
    check_equal(length(buildings_of(BuildingType.gold_mine)), mines, "the gold mines of a rich city")

    set_governor_option("mine_gold", 0)
    set_governor_option("mine_funds", GOLD_FUNDS)
    save_and_load("595_governor")
    check_equal(governor_option("mine_gold"), 0, "the gold job after the load")
    check_equal(governor_option("mine_funds"), GOLD_FUNDS, "the wanted funds after the load")
}
