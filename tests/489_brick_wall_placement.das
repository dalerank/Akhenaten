require tests/land

[export]
function run_test() {
    start_city()
    check_wall_segment(BuildingType.brick_wall, WallMaterial.brick, [BuildingType.mud_wall])
}
