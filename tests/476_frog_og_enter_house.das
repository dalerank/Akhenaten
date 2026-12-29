require tests/frogs

// OG figure_frog_action (animals_wild.c) and city_frogs_create (city_disasters.c): the creation is logged; the frog has
// one animation (681) for every state but the corpse; on its way into the house it is drawn from the road to the
// footprint and hidden over it; in the house the people become homeless and the house is shut.

let FROG_WAITING = 120
let FROG_ENTERING_HOUSE = 122

[export]
function run_test() {
    start_frog_city()
    let site = build_frog_sites(1)[0]
    check(test_house_set_population(site.house, 10) >= 1, "people live in the hut")
    let frog = create_frog(site)
    check_log("Created frog {frog} at: {site.water.x}, {site.water.y}, headed for building: {site.house}")
    test_figure_set_action(frog, FROG_WAITING)
    test_figure_update_animation(frog)
    check_equal(figure_get_anim_key(frog), "walk", "the animation of a new frog")

    var entering = 0
    var drawn = 0
    for (_ in range(6000)) {
        if (figure_is_valid(frog)) {
            test_figure_action_perform(frog)
        }
        if (figure_is_valid(frog) && figure_get_action_state(frog) == FROG_ENTERING_HOUSE) {
            entering++
            drawn += test_figure_is_visible(frog)
        }
    }
    check(drawn >= 1 && drawn < entering, "the frog is drawn on {drawn} of the {entering} ticks of its way in")
    check(!figure_is_valid(frog), "the frog is gone")
    check_equal(house_population(site.house), 0, "people in the house of the frog")
    check(house_frog_days(site.house) >= 1, "the house is shut")
}
