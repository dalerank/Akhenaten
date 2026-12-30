require tests/military

[export]
function run_test() {
    var ground = start_shooting(FigureType.bolt, FigureType.warship)
    ground.check_kill(FigureType.enemy_egyptian_spear, 0)
    ground.check_shot(FigureType.hyena, 100)
    ground.check_shot(FigureType.water_carrier, 0)
}
