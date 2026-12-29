require tests/frogs

// OG animals_wild.c:443-446: a frog that cannot reach the road by its house (DIRECTION_LOST) frees the immigrant slot
// of the house, sets its distance_from_entry to 0 and dies.

[export]
function run_test() {
    start_frog_city()
    let site = build_frog_sites(1, true)[0]
    test_house_set_population(site.house, 10)
    set_building_property(site.house, "distance_from_entry", 7)
    let frog = create_frog(site)
    for (_ in range(2000)) {
        if (figure_is_valid(frog)) {
            test_figure_action_perform(frog)
        }
    }
    check(!figure_is_valid(frog), "the lost frog is dead")
    check_equal(test_building_property_int(site.house, "distance_from_entry"), 0, "the way from the entry to the house")
    check_not_equal(test_building_figure_id(site.house, HOUSE_SLOT), frog, "the slot of the house")
    check_equal(house_population(site.house), 10, "people in the house")
}
