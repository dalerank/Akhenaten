module seth

require engine_natives
require game/buildings/forts
require game/figures/batalions
require game/figures/beast_raids

struct SethRules {
    crushed_enemies : int = 10
    protection_months : int = 10
    batalion_curse_ticks : int = 96
}

let seth_rules = SethRules()

struct Uprising {
    missions : int2
    enemies : int
}

let UPRISINGS = fixed_array(
    Uprising(missions = int2(5, 7), enemies = 3),
    Uprising(missions = int2(9, 13), enemies = 6),
    Uprising(missions = int2(14, 19), enemies = 9)
)

[script_call]
function seth_sinks_ships() {
    for (id in range(1, MAX_FIGURES)) {
        if (figure_view(id).valid && get_figure(id).is_boat) {
            sink(get_figure(id))
        }
    }
}

function curse_largest_batalion() : bool {
    var largest = 0
    var most = 0
    each_batalion($(m : Formation) {
        if (int(m.num_figures) > most) {
            largest = int(m.id)
            most = int(m.num_figures)
        }
    })
    if (largest == 0) {
        return false
    }

    var m & = unsafe(get_formation(largest))
    for (place in range(FORMATION_FIGURES)) {
        let id = figure_at_place(m, place)
        if (id > 0) {
            get_figure(id).action_state = int16(int(SoldierAction.returning_to_barracks))
        }
    }
    m.cursed_by_seth = int16(seth_rules.batalion_curse_ticks)
    count_formation_figures()
    return true
}

function start_uprising() {
    for (uprising in UPRISINGS) {
        if (mission().id >= uprising.missions.x && mission().id <= uprising.missions.y
            && launch_invasion(EnemyType.barbarian, uprising.enemies, 0, "")) {
            show_god_text(int(God.god_seth), "message_local_wrath_of_seth")
        }
    }
}

function start_asp_raid() : bool {
    return (game_feature("gameplay_seth_asp_raid")
        && start_beast_raid(FigureType.asp, fixed_array(BuildingType.temple_seth, BuildingType.temple_complex_seth)))
}

function destroy_largest_fort() : bool {
    var largest = 0
    var most = 0
    each_building($(var b : Building) {
        if (garrison_of(b.building_type) == FigureType.none) {
            return
        }
        let soldiers = int(get_formation(int(b.formation_id)).num_figures)
        if (soldiers > most) {
            largest = int(b.id)
            most = soldiers
        }
    })
    if (largest == 0) {
        return false
    }
    disable_undo()
    unsafe(get_building(largest)).collapse()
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
    } elif (curse_largest_batalion()) {
        show_god_text(int(God.god_seth), "message_wrath_of_seth_2")
        start_uprising()
        show_god_text(int(God.god_seth), "message_hailstorm_wrath_of_seth")
    } elif (start_asp_raid()) {
        show_god_text(int(God.god_seth), "message_wrath_of_seth_asps")
    } else {
        show_god_text(int(God.god_seth), "message_wrath_of_seth_noeffect")
        show_god_text(int(God.god_seth), "message_hailstorm_wrath_of_seth")
    }
}

[script_call]
function seth_minor_curse() {
    show_god_text(int(God.god_seth), destroy_largest_fort() ? "message_seth_is_upset" : "message_wrath_of_seth_noeffect")
}
