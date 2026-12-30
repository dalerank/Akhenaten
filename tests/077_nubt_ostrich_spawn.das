require tests/integral_test

[export]
function run_test() {
    game_load_mission(0, 1)
    let ostriches = test_count_figures(FigureType.ostrich)
    check(ostriches >= 1, "{ostriches} ostriches in the first mission")
}
