require tests/ships

// The shipwright goes on with the ship it repaired before a save, not with the waiting ship of the lowest number.

let SAVE = "test_shipyard_repair.svx"

[export]
function run_test() {
    let yard = place_shipyard()
    building_at(yard).store_resource(Resource.timber, 100)
    let later = create_figure(FigureType.warship, map_center())
    let first = create_figure(FigureType.warship, map_center())
    check(first > later, "the first ship to repair has the higher number")
    for (ship in fixed_array(first, later)) {
        test_figure_set_damage(ship, 40)
        check_equal(test_shipyard_queue_ship(yard, ship), 1, "the ship {ship} waits for the shipwright")
    }
    test_building_update_day(yard)
    check_equal(test_shipyard_repair_fid(yard), first, "the ship under repair")

    save_and_load(SAVE)
    check_equal(test_shipyard_is_reparing(yard), 1, "the shipwright repairs after loading")
    check_equal(test_shipyard_repair_fid(yard), first, "the ship under repair after loading")
}
