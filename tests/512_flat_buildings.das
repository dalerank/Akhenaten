require tests/integral_test

function check_flat(palace : int; flat, raised : int; when : string) {
    check_equal(city_flat_should_flatten(palace), flat, "the palace is flat {when}")
    check_equal(city_flat_is_raised(palace), raised, "the palace is raised {when}")
}

[export]
function run_test() {
    test_ensure_city_session()
    set_feature("gameui_flat_buildings", true)
    let palace = create_building(BuildingType.village_palace)
    city_flat_buildings_set(0)
    check_flat(palace, 0, 0, "with the view off")

    city_flat_buildings_set(1)
    check_equal(city_flat_buildings_active(), 1, "the view is on")
    check_flat(palace, 1, 0, "with the view on")
    city_flat_toggle_raised(palace)
    check_flat(palace, 0, 1, "after a click")
    city_flat_toggle_raised(palace)
    check_flat(palace, 1, 0, "after the second click")

    city_set_current_overlay(Overlay.fire)
    check_flat(palace, 0, 0, "under the overlay of fire")
    city_set_current_overlay(Overlay.none)
    check_flat(palace, 1, 0, "after the overlay")
    check_equal(city_flat_buildings_active(), 1, "the view after the overlay")

    city_flat_toggle_raised(palace)
    city_flat_buildings_set(0)
    check_flat(palace, 0, 0, "after the view is off")
    check_equal(city_flat_buildings_active(), 0, "the view is off")
}
