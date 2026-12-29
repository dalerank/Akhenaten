require tests/animals

// Corpse lifetime: OG figure_combat_handle_corpse runs once per tick and removes the corpse on tick 128
// (FIGURE_CORPSE_LAST_TICK 127) for every figure type.

[export]
function run_test() {
    test_reload_city_session()
    city_remove_animals()
    let tile = find_herd_tile(FigureType.ostrich)
    check_corpse(create_figure(FigureType.hyena, tile))
    check_corpse(create_figure(FigureType.crocodile, tile))
    check_corpse(create_figure(FigureType.ostrich, tile))
}
