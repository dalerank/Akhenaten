require tests/pyramid_crews

function check_material(kind : BuildingType; tile : int2; material : Resource) {
    let id = test_building_place(kind, tile)
    check_building_placed(id, kind)
    check_equal(worker_block_material_for(id, 0), int(material), "the blocks of {kind}, {material}")
}

[export]
function run_test() {
    start_monument_city()
    check_material(BuildingType.small_pyramid, int2(62), Resource.stone)
    check_material(MUDBRICK, int2(74, 62), Resource.bricks)
}
