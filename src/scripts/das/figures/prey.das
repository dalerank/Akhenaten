module prey

let boats = fixed_array(
    FigureType.fishing_boat, FigureType.trade_ship, FigureType.ferry_boat, FigureType.transport_ship,
    FigureType.warship, FigureType.shipwreck, FigureType.enemy_transport, FigureType.enemy_warship,
    FigureType.enemy_egyptian_transport_ship, FigureType.enemy_egyptian_warship
)

function add_boats(var prey : figure_type_list) {
    for (boat in boats) {
        prey.push(boat)
    }
}
