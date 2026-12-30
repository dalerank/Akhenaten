require tests/ships

// OG shipwright: a warship that waits for repair is taken the next day, and every day of repair takes 1 timber.

[export]
function run_test() {
    let yard = place_shipyard()
    check_repair(yard, create_figure(FigureType.warship, map_center()))
}
