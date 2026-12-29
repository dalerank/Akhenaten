require tests/military

// OG figure_javelin_action: a javelin hits enemies and predators for ((20 - missile defence) * attack) / 20 with the
// attack of its shooter, 6 for a warship; citizens and herds are no targets.

[export]
function run_test() {
    var ground = start_shooting(FigureType.javelin, FigureType.warship)
    ground.check_shot(FigureType.enemy_egyptian_spear, 5)
    ground.check_shot(FigureType.hyena, 6)
    ground.check_shot(FigureType.water_carrier, 0)
    ground.check_shot(FigureType.ostrich, 0)
    ground.check_kill(FigureType.enemy_egyptian_spear, 46)
}
