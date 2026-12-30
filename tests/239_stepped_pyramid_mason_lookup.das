require tests/pyramid_crews

[export]
function run_test() {
    let pyramid = start_crew(BuildingType.small_stepped_pyramid).pyramid
    let mason = create_figure(FigureType.stonemason, CREW_SITE + int2(0, 3))
    check_equal(monument_waiting_mason(*building_at(pyramid)), 0, "a waiting stonemason before the work")
    check(test_pyramid_park_waiting_mason(pyramid, mason) != 0, "the stonemason waits for a block")
    check_equal(monument_waiting_mason(*building_at(pyramid)), mason, "the waiting stonemason")
}
