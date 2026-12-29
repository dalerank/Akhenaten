require tests/tombs

[export]
function run_test() {
    start_monument_city()
    let tomb = place_royal_tomb(BuildingType.small_royal_tomb, TOMB_SITE, 167)
    check_lamps(tomb, 0, true, "in a new tomb")
    check_equal(test_royal_tomb_idle(tomb), 1, "a new tomb is dark")
    check_equal(site_for(FigureType.stonemason), -1, "the part for a stonemason without lamps")

    test_monument_add_resource(tomb, Resource.lamps, 400)
    check_lamps(tomb, 400, false, "after a sled")
    check_equal(test_royal_tomb_idle(tomb), 0, "a tomb with lamps is not dark")
    check_equal(site_for(FigureType.stonemason), 0, "the part for a stonemason with lamps")
    check_equal(site_for(FigureType.tomb_artisan), -1, "the part for an artisan in a new tomb")

    let mason = test_royal_tomb_attach_worker(tomb, FigureType.stonemason)
    check(mason != 0 && part_worker(tomb, 0) == mason, "the stonemason of the main chamber")
    check_lamps(tomb, 300, false, "with a stonemason at work")
    check_equal(site_for(FigureType.stonemason), -1, "the part for a second stonemason")
    check_equal(test_royal_tomb_work(mason, FULL_LAMPS), 400, "the ticks of the stonemason")
    check_equal(part_stage(tomb, 0), 2, "the stage of the cut chamber")
    check_lamps(tomb, 300, true, "after the stonemason")

    test_royal_tomb_set_lamp_stock(tomb, 99)
    check_equal(site_for(FigureType.tomb_artisan, 2), -1, "the part for an artisan with 99 lamps")
    test_royal_tomb_set_lamp_stock(tomb, 100)
    check_equal(site_for(FigureType.tomb_artisan, 2), 0, "the part for an artisan with 100 lamps")
}

function check_lamps(tomb, stock : int; wanted : bool; when : string) {
    check_equal(test_royal_tomb_lamp_stock(tomb), stock, "the lamps {when}")
    check_equal(test_royal_tomb_wants_lamps(tomb) != 0, wanted, "the tomb wants lamps {when}")
}
