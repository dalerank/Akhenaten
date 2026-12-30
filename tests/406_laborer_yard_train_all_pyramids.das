require tests/pyramid_crews

let KINDS = fixed_array(MUDBRICK, BuildingType.small_mastaba, BuildingType.small_stepped_pyramid,
    BuildingType.small_pyramid, BuildingType.small_bent_pyramid)

[export]
function run_test() {
    for (kind in KINDS) {
        let crew = start_delivery(kind)
        let ticks = ticks_until(200) {
            return !in_action(crew.laborer, Laborer.to_yard) && !in_action(crew.laborer, Laborer.at_yard)
        }
        check(ticks > 0, "the laborer of {kind} leaves the yard")
        check_action(crew.laborer, Laborer.sled_at_ramp, "of the laborer of {kind} after the yard")
        wait_for_train(crew)
        wait_for_delivery(crew.laborer)
    }
}
