require tests/tombs

[export]
function run_test() {
    start_monument_city()
    test_sentiment_set(10)
    let tombs = fixed_array(place_finished(BuildingType.small_mastaba, int2(40)), place_finished(BuildingType.small_mastaba, int2(55)))
    ask_for_linen(8, 0)
    check_equal(test_monument_add_burial_stock(tombs[0], Resource.linen, 3), 3, "the linen for the first tomb")
    check_equal(test_monument_add_burial_stock(tombs[1], Resource.linen, 1), 1, "the linen for the second tomb")
    check_equal(linen_delivered(), 4, "the linen in both tombs")

    let robber = start_robber(0)
    let robbed = int(figure_at(robber).destination_building_id)
    check(robbed == tombs[0] || robbed == tombs[1], "the tomb of the robber {robbed}")
    check(plunder_tomb(robber), "the robber plunders the tomb")
    check_equal(linen_delivered(), 3, "the linen after the theft")
    for (tomb, linen in tombs, fixed_array(3, 1)) {
        check_equal(test_monument_burial_stock(tomb, Resource.linen), tomb == robbed ? linen - 1 : linen, "the linen in the tomb {tomb}")
    }
}
