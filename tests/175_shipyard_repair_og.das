require tests/ships

[export]
function run_test() {
    let yard = place_shipyard()
    check_repair(yard, create_figure(FigureType.warship, map_center()))
}
