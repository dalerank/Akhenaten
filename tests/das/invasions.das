module invasions shared public

require tests/military public

function start_invasion_session() {
    test_reload_city_session()
    test_clear_enemy_formations()
    test_set_scenario_enemy_id(int(EnemyType.barbarian))
    test_invasion_points_clear()
    test_invasion_land_point_set(0, 0, map_center().y)
    test_kingdom_set_rating(5)
}

function invade_west(army : ForeignArmy; x : int = 2) : int {
    var placed = army
    placed.tilex = x
    placed.tiley = map_center().y
    return start_foreign_army_invasion(placed)
}

function send_royal_army(size, invasion_id : int; y : int = 0) : int {
    let kind = int(InvasionSpawnKind.kingdome)
    let army = ForeignArmy(enemy = EnemyType.egyptian, spawn_kind = kind, size = size, invasion_id = invasion_id,
        tilex = 2, tiley = map_center().y + y)
    let seq = start_foreign_army_invasion(army)
    check(seq > 0, "Pharaoh sends the army {invasion_id}")
    test_pump_frames(4)
    test_figures_update()
    check_equal(test_kingdome_invasion_favour_only(), 1, "the army {invasion_id} comes for low favour")
    return seq
}

function remove_royal_army() {
    test_clear_enemy_formations()
    test_poof_kingdome_figures()
    test_figures_update()
}

function enemy_formation_ids() : array<int> {
    var ids : array<int>
    var id = next_formation(0)
    while (id != 0) {
        let m & = unsafe(get_formation(id))
        if (!m.is_herd && !m.own_batalion) {
            ids.push(id)
        }
        id = next_formation(id)
    }
    return <- ids
}

function add_invasion_event(invader : EventInvader; amount, months : int; year : int = 1; route : int = 1) : int {
    return test_invasion_event_add(year, 0, int(invader), amount, months, route)
}

function add_favour_master(child : int; invader : EventInvader) : int {
    let master = add_invasion_event(invader, 30, 1, 0)
    test_event_set_trigger(master, int(EventTriggerType.by_favour))
    test_event_set_parent(child, master)
    return master
}

function run_invasion_month(year, month : int) {
    test_simtime_set(year, month)
    test_process_invasions()
}
