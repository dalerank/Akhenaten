require tests/military

[export]
function run_test() {
    var ground = start_shooting(FigureType.javelin, FigureType.warship)
    ground.check_shot(FigureType.enemy_egyptian_spear, 5)
    ground.check_shot(FigureType.hyena, 6)
    ground.check_shot(FigureType.water_carrier, 0)
    ground.check_shot(FigureType.ostrich, 0)
    ground.check_kill(FigureType.enemy_egyptian_spear, 46)
}
