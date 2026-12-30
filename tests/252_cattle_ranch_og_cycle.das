require tests/industry

[export]
function run_test() {
    start_city()
    var ranch = Workshop(id = place_checked(BuildingType.cattle_ranch), product = Resource.meat,
        materials <- [Resource.straw])
    staff_building(ranch.id, STAFF)
    make_days(ranch.id, 1)
    ranch.check_state(0, 0, "without straw")
    ranch.fill(LOAD)
    ranch.check_cycle()

    ranch.fill(2 * LOAD)
    make_days(ranch.id, 40)
    test_building_spawn_figure(ranch.id)
    ranch.check_state(DONE, 2 * LOAD, "while the cart is away")
}
