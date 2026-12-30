module console_army

require buildings/forts

let ENEMY_FACTION = 0
let RAID_SIZE = 10
let RAID_TARGETS = 5

[console_command]
function force_fill_fort() {
    for (id in range(1, MAX_BUILDINGS)) {
        let fort = building_at(id)
        if (fort == null || garrison_of(fort.building_type) == FigureType.none) {
            continue
        }
        let m & = unsafe(get_formation(int(fort.formation_id)))
        let missing = int(m.max_figures) - int(m.num_figures)
        if (missing > 0) {
            muster(m, get_building(int(fort.next_part_building_id)).tile, missing)
            return
        }
    }
}

[console_command]
function spawn_enemy_figure(var args : ConsoleArgs) {
    let kind = args.int(0)
    let x = args.int(-1)
    let y = args.int(-1)
    var enemy = spawn_figure(kind, x >= 0 && y >= 0 ? Tile(x, y) : tile_under_mouse())
    if (enemy == null) {
        send_city_warning("spawn_enemy_figure: bad type or tile")
        return
    }
    if (!start_enemy(*enemy)) {
        enemy.poof()
        send_city_warning("spawn_enemy_figure: create failed (need enemy type)")
        return
    }
    set_faction(*enemy, ENEMY_FACTION)
    send_city_warning("Spawned enemy figure")
}

function spawn_enemy_ship(var args : ConsoleArgs; kind : int; what : string) {
    let x = args.int(0)
    let y = args.int(0)
    let water = free_water_tile(x >= 0 && y >= 0 ? Tile(x, y) : tile_under_mouse())
    if (!water.valid) {
        send_city_warning("No water tile for {what}")
        return
    }
    var ship = spawn_figure(kind, water)
    if (ship == null) {
        send_city_warning("Failed to spawn {what}")
        return
    }
    set_faction(*ship, ENEMY_FACTION)
    send_city_warning("Spawned {what}")
}

[console_command]
function spawn_enemy_transport(var args : ConsoleArgs) {
    let enemy = args.int(0)
    spawn_enemy_ship(args, enemy_transport_type(enemy), "enemy transport")
}

[console_command]
function spawn_enemy_warship(var args : ConsoleArgs) {
    let enemy = args.int(0)
    spawn_enemy_ship(args, enemy_warship_type(enemy), "enemy warship")
}

[console_command]
function start_invasion(var args : ConsoleArgs) {
    let enemy = args.int(0)
    let size = args.int(0)
    let x = args.int(0)
    let y = args.int(0)
    let want_destroy = args.int(0)
    let via_sea = args.int(0) != 0
    start_invasion(enemy, size, x, y, want_destroy, via_sea)
    send_city_warning("Started invasion")
}

[console_command]
function start_invasion_fast() {
    launch_invasion(EnemyType.barbarian, RAID_SIZE, RAID_TARGETS, "message_barbarians_attack")
}

[console_command]
function sink_all_ships() {
    for (id in range(1, MAX_FIGURES)) {
        let ship = figure_view(id)
        if (ship.valid && (ship.figure_type == FigureType.trade_ship || ship.figure_type == FigureType.fishing_boat)) {
            sink(get_figure(id))
        }
    }
}
