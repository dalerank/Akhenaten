require tests/animals

// FIGURE_SCORPION death: OG Figure_model row 104 (7 hit points), the corpse stays 128 ticks
// (figure_combat_handle_corpse) on the SCORPION_DEATH sprites, PREDATOR_DYING (12) turns into a corpse after
// WILD_DYING_TICKS (500), and the death image is SCORPION_DEATH + min(wait, 5) without a direction (wild_image).

[export]
function run_test() {
    test_reload_city_session()
    check_predator_death(FigureType.scorpion, 7)
    check_death_images(FigureType.scorpion, 1)
}
