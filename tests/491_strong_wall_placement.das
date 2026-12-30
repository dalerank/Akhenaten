require tests/land

[export]
function run_test() {
    start_city()
    check_equal(int(BuildingType.wall), 169, "the id of the strong wall in the saves")
    check_wall_segment(BuildingType.wall, WallMaterial.strong, [BuildingType.mud_wall, BuildingType.brick_wall])
}
