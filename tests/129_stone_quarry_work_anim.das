require tests/industry

let WORK = "work_2"

function work_animation(quarry, workers : int) : string {
    test_building_set_workers(quarry, workers)
    test_building_update_day(quarry)
    return string(test_building_slot_anim_key(quarry, 0))
}

[export]
function run_test() {
    start_city()
    let center = map_center()
    add_rocks(center)
    let quarry = place_checked(BuildingType.stone_quarry, center)
    let staff = int(building_at(quarry).max_workers)
    check(staff >= 2, "the staff of a quarry, got {staff}")
    check_equal(work_animation(quarry, staff / 2 + 1), WORK, "the animation above half the staff")
    check_not_equal(work_animation(quarry, staff / 2), WORK, "the animation at half the staff")
}
