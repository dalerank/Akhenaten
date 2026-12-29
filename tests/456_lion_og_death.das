require tests/animals

// FIGURE_LION death: OG Figure_model row 103 (12 hit points), the corpse stays 128 ticks (figure_combat_handle_corpse)
// on the LION_DEATH sprites, PREDATOR_DYING (12) turns into a corpse after WILD_DYING_TICKS (500), and the death image
// is LION_DEATH + min(wait, 5) * 8 + direction (wild_image).

[export]
function run_test() {
    test_reload_city_session()
    check_predator_death(FigureType.lion, 12)
    check_death_images(FigureType.lion, 8)
}
