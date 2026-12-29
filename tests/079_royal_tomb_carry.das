require tests/tombs

let TOMB = BuildingType.small_royal_tomb

[export]
function run_test() {
    start_monument_city()
    allow_building(TOMB)
    prepare_tomb_site(TOMB, TOMB_SITE)
    campaign_carry_clear()
    campaign_carry_set_monument(0, int(TOMB), 1, 1, 0, 0)
    check_equal(campaign_carry_monument_type(0), int(TOMB), "the monument to carry")
    campaign_carry_apply_monuments()
    test_pump_frames(2)

    let tomb = find_carried(TOMB)
    if (check(tomb != 0, "the tomb of the last mission stands in the city")) {
        check_equal(length(monument_parts(tomb)), 167, "the parts of the carried tomb")
        check_equal(test_monument_funeral_done(tomb), 1, "the funeral of the carried tomb is over")
        check_equal(test_monument_phase(tomb), FINISHED, "the stage of the carried tomb")
    }
}
