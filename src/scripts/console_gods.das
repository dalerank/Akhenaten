module console_gods

require strings

let GOD_NAMES = fixed_array("osiris", "ra", "ptah", "seth", "bast")
let CALM_MOOD = 50

[console_command]
function god_minor_blessing(var args : ConsoleArgs) {
    let god = find_index(GOD_NAMES, args.text(""))
    if (god >= 0) {
        minor_blessing(god)
        send_city_warning("Cheated minor blessing")
    }
}

[console_command]
function god_major_blessing(var args : ConsoleArgs) {
    major_blessing(args.int(0))
    send_city_warning("Casted major upset")
}

[console_command]
function god_minor_curse(var args : ConsoleArgs) {
    minor_curse(args.int(0))
    send_city_warning("Casted major upset")
}

[console_command]
function god_major_curse(var args : ConsoleArgs) {
    major_curse(args.int(0))
    send_city_warning("Casted upset")
}

[console_command]
function ra_no_trade(var args : ConsoleArgs) {
    let months = args.int(0)
    religion().ra_no_traders_months_left = months
    religion().ra_harshly_reduced_trading_months_left = months
    show_console_text("Ra no month trade {months}")
}

[console_command]
function reset_god_moods() {
    for (id in range(MAX_GODS)) {
        var god & = unsafe(god_state(id))
        god.target_mood = uint8(CALM_MOOD)
        god.mood = uint8(CALM_MOOD)
        god.wrath_bolts = uint8(0)
        god.happy_ankhs = uint8(0)
        god.blessing_done = false
        god.curse_done = false
    }
    print("God moods reset to initial values ({CALM_MOOD})\n")
}

[console_command]
function show_god_message(var args : ConsoleArgs) {
    let name = args.text("")
    let message = args.text("")
    if (name == "" || message == "") {
        print("Usage: show_god_message <god_id> <message_id>\n")
        print("God IDs: 0=Osiris, 1=Ra, 2=Ptah, 3=Seth, 4=Bast\n")
        return
    }
    let god = to_int(name)
    if (god < 0 || god >= MAX_GODS) {
        print("Invalid god ID. Valid range: 0-{MAX_GODS - 1}\n")
        return
    }
    show_god_text(god, message)
    print("Showing message from god {god} with message_id: {message}\n")
}
