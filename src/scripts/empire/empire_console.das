module empire_console

require engine_natives

[console_command]
function empire_route_debug(var args : ConsoleArgs) {
    let mode = args.text("")
    let on = mode == "1" || mode == "on"
    let off = mode == "0" || mode == "off"
    empire_map_show_route_points(on || (!off && !empire_map_shows_route_points()))
    print("empire_route_debug_points: {empire_map_shows_route_points()}\n")
}

[console_command]
function distant_battle_test(var args : ConsoleArgs) {
    let strength = args.int(50)
    distant_battle_cheat_setup_test(strength > 0 ? strength : 50, args.int(0))
}

[console_command]
function save_empire_routes() {
    save_empire_routes("empire_routes.js")
}

[console_command]
function siege_city(var args : ConsoleArgs) {
    let id = args.int(0)
    let c & = unsafe(trade_city(id))
    if (c.in_use && c.can_trade) {
        besiege(id)
        print("City {id} is now under siege!\n")
    } else {
        print("City {id} cannot be sieged!\n")
    }
}

[console_command]
function end_siege(var args : ConsoleArgs) {
    let id = args.int(0)
    if (id == 0) {
        lift_all_sieges()
        print("All sieges ended!\n")
    } else {
        lift_siege(id)
        print("Siege ended for city {id}\n")
    }
}

function yes_or_no(value : bool) : string {
    return value ? "Yes" : "No"
}

[console_command]
function list_cities() {
    print("Empire Cities Status:\n")
    for (id in range(MAX_EMPIRE_CITIES)) {
        let c & = unsafe(trade_city(id))
        if (c.in_use) {
            print("City {id}: Type={int(c.kind)}, Open={yes_or_no(c.is_open)}, Sieged={yes_or_no(c.is_sieged)}, CanTrade={yes_or_no(c.can_trade)}\n")
        }
    }
}

[console_command]
function empire_traders_reset() {
    clear_empire_traders()
    log_info("Cleared all empire traders")
}

[console_command]
function empire_traders_create(var args : ConsoleArgs) {
    send_empire_trader(args.int(0))
}

[console_command]
function empire_traders_update() {
    update_empire_traders()
    log_info("Updated all empire traders")
}
