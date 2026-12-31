module seth

require engine_natives
require game/figures/batalions
require game/figures/beast_raids
require game/city/hailstorm

struct SethRules {
    crushed_enemies : int = 10
    protection_months : int = 10
}

let seth_rules = SethRules()

[script_call]
function seth_sinks_ships() {
    for (id in range(1, MAX_FIGURES)) {
        if (figure_view(id).valid && get_figure(id).is_boat) {
            sink(get_figure(id))
        }
    }
}

function has_company() : bool {
    var found = false
    each_batalion($(m : Formation) {
        found ||= int(m.num_figures) > 0
    })
    return found
}

function start_asp_raid() : bool {
    return (game_feature.gameplay_seth_asp_raid && !has_company()
        && start_beast_raid(FigureType.asp, fixed_array(BuildingType.temple_seth, BuildingType.temple_complex_seth)))
}

function destroy_best_fort() : bool {
    var fort = 0
    var most = 0
    each_batalion($(m : Formation) {
        if (int(m.experience) >= most) {
            fort = int(m.building_id)
            most = int(m.experience)
        }
    })
    if (fort == 0) {
        return false
    }
    disable_undo()
    unsafe(get_building(fort)).collapse()
    update_land_routing()
    return true
}

[script_call]
function seth_major_blessing() {
    religion().seth_crush_enemy_troops = seth_rules.crushed_enemies
    show_god_text(int(God.god_seth), "message_blessing_trade_from_seth")
}

[script_call]
function seth_minor_blessing() {
    religion().seth_protect_player_troops_months = seth_rules.protection_months
    show_god_text(int(God.god_seth), "message_minor_blessing_from_seth")
}

[script_call]
function seth_major_curse() {
    if (random_crt() % 2 == 0) {
        seth_sinks_ships()
        show_god_text(int(God.god_seth), "message_wrath_of_seth")
    } elif (start_asp_raid()) {
        show_god_text(int(God.god_seth), "message_wrath_of_seth_asps")
    } else {
        start_hailstorm()
        show_god_text(int(God.god_seth), "message_hailstorm_wrath_of_seth")
    }
}

[script_call]
function seth_minor_curse() {
    show_god_text(int(God.god_seth), destroy_best_fort() ? "message_seth_is_upset" : "message_wrath_of_seth_noeffect")
}
