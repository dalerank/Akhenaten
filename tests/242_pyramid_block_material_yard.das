require tests/pyramid_crews

let PYRAMID = BuildingType.small_stepped_pyramid

[export]
function run_test() {
    var crew = start_crew(PYRAMID)
    crew.mason = create_figure(FigureType.stonemason, crew.tile + int2(0, 3))
    check(test_pyramid_park_waiting_mason(crew.pyramid, crew.mason) != 0, "the stonemason waits for a block")
    crew.send_laborer(crew.tile + int2(0, 3))
    check(!lives(crew.laborer), "a laborer leaves without a yard")

    crew.open_yard(LOAD - 100)
    crew.send_laborer(crew.tile + int2(0, 3))
    check(!lives(crew.laborer), "a laborer leaves with less than a load in the yard")

    check(test_storage_yard_add_resource(crew.yard, Resource.stone, 100), "the yard takes stone")
    crew.send_laborer(crew.tile + int2(0, 3))
    check(lives(crew.laborer), "a laborer goes for a full load")
    check_carries(crew.laborer, Resource.stone)
}
