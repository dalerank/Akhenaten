require tests/monuments

let BLOCKS = 55
let COURSES = 6

[export]
function run_test() {
    start_monument_city()
    build_by_blocks(BuildingType.small_mastaba, map_center() - int2(5, 2), BLOCKS, COURSES)
}
