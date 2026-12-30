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
