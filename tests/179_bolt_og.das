require tests/military

// OG figure_bolt_action: a bolt hits enemies and predators for ((30 - missile defence) / 20) * 100, the attack of the
// bolt itself; citizens are no targets. A hyena with exactly its 100 points of damage lives.

[export]
function run_test() {
    var ground = start_shooting(FigureType.bolt, FigureType.warship)
    ground.check_kill(FigureType.enemy_egyptian_spear, 0)
    ground.check_shot(FigureType.hyena, 100)
    ground.check_shot(FigureType.water_carrier, 0)
}
