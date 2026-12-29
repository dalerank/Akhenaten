require tests/military

// Soldiers carried over from the last city wait for a fort of their kind. The first such fort takes them all; any other
// building ends the offer, and so does the menu.

let INFANTRY = 0
let ARCHERS = 1
let CHARIOTEERS = 2

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(50000)
    campaign_carry_clear()
    campaign_carry_set_slot(INFANTRY, 12, 1, 70)
    campaign_carry_set_slot(CHARIOTEERS, 9, 1, 65)
    check_equal(campaign_carry_slot_figures(INFANTRY), 12, "infantry of the last city")
    check_equal(campaign_carry_slot_figures(CHARIOTEERS), 9, "charioteers of the last city")

    campaign_carry_activate(1 << INFANTRY | 1 << CHARIOTEERS)
    check_equal(campaign_carry_pending_mask(), 5, "the kinds that wait")
    check(campaign_carry_slot_pending(INFANTRY) != 0, "infantry waits")
    check(campaign_carry_slot_pending(CHARIOTEERS) != 0, "charioteers wait")
    check(campaign_carry_slot_pending(ARCHERS) == 0, "no archers wait")

    let fort = place_fort(BuildingType.fort_infantry)
    test_pump_frames(2)
    check(campaign_carry_slot_pending(INFANTRY) == 0, "infantry is in its fort")
    check(formation_of(fort) != 0, "the fort has a legion")
    check_equal(int(get_formation(formation_of(fort)).num_figures), 12, "soldiers of the fort")

    campaign_carry_set_slot(CHARIOTEERS, 9, 1, 65)
    campaign_carry_activate(1 << CHARIOTEERS)
    check(campaign_carry_slot_pending(CHARIOTEERS) != 0, "charioteers wait again")
    campaign_carry_expire_troops()
    check_equal(campaign_carry_pending_mask(), 0, "the kinds that wait after another building")

    campaign_carry_set_slot(INFANTRY, 8, 0, 50)
    campaign_carry_activate(1 << INFANTRY)
    campaign_carry_clear()
    check_equal(campaign_carry_pending_mask(), 0, "the kinds that wait after the menu")
}
