require tests/ships

[export]
function run_test() {
    let wharf = place_wharf(BuildingType.warship_wharf, 3, 15)
    check_wharf_walkers(wharf)
    request_ships(wharf)
    check(test_warships_requested() >= 1, "warships asked for, {test_warships_requested()}")
}
