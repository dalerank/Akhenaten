require tests/animals

// FIGURE_ASP death: OG Figure_model row 102 (10 hit points), the corpse stays 128 ticks
// (figure_combat_handle_corpse) on the ASP_DEATH sprites, PREDATOR_DYING (12) turns into a corpse.

[export]
function run_test() {
    test_reload_city_session()
    check_predator_death(FigureType.asp, 10)
}
