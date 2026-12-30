require tests/festivals

function send_celebrant() : int {
    spawn_festival_priests(10)
    let celebrants <- figures_of(PRIEST)
    check_equal(length(celebrants), 1, "celebrants of one temple")
    return celebrants[0]
}

[export]
function run_test() {
    start_festival_city(10)
    let center = map_center()
    place_festival_square(center + int2(5, -2))
    place_home(BuildingType.temple_ptah, center + int2(-8, 1))
    update_festival_city()
    let celebrant = send_celebrant()
    check_not_equal(next_arrival(celebrant), NOWHERE, "the celebrant comes to the square")

    test_destroy_buildings_of_type(BuildingType.festival_square)
    test_city_buildings_update_tick()
    for (_ in range(3)) {
        test_figure_action_perform(celebrant)
    }
    check(!figure_is_valid(celebrant), "the celebrant is gone with the square")

    let lost = send_celebrant()
    for (_ in range(5000)) {
        if (figure_is_valid(lost)) {
            test_figure_action_perform(lost)
        }
    }
    check(!figure_is_valid(lost), "a celebrant without a square is gone")
}
