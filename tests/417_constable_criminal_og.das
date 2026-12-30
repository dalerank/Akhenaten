require tests/law

// OG has no search for criminals and no arrest: a constable fights a criminal on the tile where it walks into him
// (military.c category_attacks 2 -> 4). The criminal dies of the hits and the constable walks on.

let CONSTABLE = FigureType.constable
let CRIMINAL = FigureType.robber

[export]
function run_test() {
    let station = start_law_post(BuildingType.police_station, CONSTABLE, 6)
    let constable = station.send_walker()
    let near = create_figure(CRIMINAL, station.tile + int2(3, 3))
    act(constable, 200)
    check(is_alive(near), "a robber near the constable is not arrested")
    check_law_action(constable, LawAction.roaming, "the constable does not chase a robber")

    let tile = figure_get_tile(constable)
    let robber = create_figure(CRIMINAL, tile)
    check_equal(test_figure_combat_attack_at(constable, tile.x, tile.y), 1, "the attack on a robber on its tile")
    for (_ in range(500)) {
        if (is_alive(robber)) {
            test_figure_action_perform(constable)
        }
    }
    check(!is_alive(robber), "the robber dies of the hits")
    act(constable, 1)
    check_equal(test_figure_in_attack(constable), 0, "the fight is over")
    check_law_action(constable, LawAction.roaming, "the constable walks on")
}
