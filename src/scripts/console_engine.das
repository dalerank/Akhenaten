module console_engine

require strings

[console_command]
function memory() {
    log_memory()
    print("memory: total {memory_total():.2f} MiB, pack_textures {memory_of_packs():.2f} MiB ({memory_pack_textures()} allocs)\n")
}

[console_command]
function profile_memory(var args : ConsoleArgs) {
    trace_allocations(args.int(0) != 0)
}

[console_command]
function reload_scripts() {
    print("Reloading the scripts...\n")
    request_script_reload()
}

[console_command]
function savefeatures() {
    save_all_features()
}

[console_command]
function playtrack(var args : ConsoleArgs) {
    play_track(args.text(""))
}

[console_command]
function save_map(var args : ConsoleArgs) {
    let file = args.text("")
    if (file == "") {
        print("Error: Please provide a filename.\n")
        print("Usage: save_map <filename>\n")
        print("Example: save_map my_custom_map\n")
        return
    }
    if (!game_is_running()) {
        print("Error: No active game session. Please load a map or start a mission first.\n")
        return
    }
    print(save_map_file(file) ? "Map saved successfully!\n" : "Error: Failed to save map.\n")
}

[console_command]
function ui_debug(var args : ConsoleArgs) {
    var windows & = unsafe(imgui_debug_windows())
    let what = args.text("")
    if (what == "ids") {
        windows.id_stack = !windows.id_stack
    } elif (what == "log") {
        windows.debug_log = !windows.debug_log
    } elif (what == "off") {
        windows.metrics = false
        windows.id_stack = false
        windows.debug_log = false
    } else {
        windows.metrics = !windows.metrics
    }
}

[console_command]
function gov_journal(var args : ConsoleArgs) {
    let mode = args.text("flush")
    if (mode == "on" || mode == "off") {
        enable_governor_journal(mode == "on")
    } elif (mode != "flush") {
        print("usage: gov_journal [on | off | flush]\n")
        return
    }
    flush_governor_journal()
    let state = governor_journal_enabled() ? "on" : "off"
    print("governor journal {state}, {governor_journal_open() ? "writing" : "closed"}\n")
}

[console_command]
function reference_run(var args : ConsoleArgs) {
    let what = args.text("{mission().id}")
    if (what == "stop") {
        stop_reference()
        print("reference playthrough stopped\n")
        return
    }
    let id = to_int(what)
    if ("{id}" != what) {
        print("usage: reference_run [mission number | stop]\n")
        return
    }
    if (!has_reference(id)) {
        print("no reference playthrough for mission {id}\n")
        return
    }
    if (!start_reference(id)) {
        print("mission {id} failed to load\n")
        return
    }
    print("reference playthrough for mission {id} started\n")
}

[console_command]
function residency_atlas(var args : ConsoleArgs) {
    let what = args.text("")
    if (what == "on") {
        atlas_enable(args.int(0))
        atlas_preview(true)
        print("residency_atlas: recording on, preview on\n")
    } elif (what == "off") {
        atlas_disable()
        atlas_preview(false)
        print("residency_atlas: recording off, redirect off, preview off\n")
    } elif (what == "reset") {
        atlas_reset()
        print("residency_atlas: reset\n")
    } elif (what == "render") {
        let on = args.text("") == "on"
        atlas_render(on)
        print("residency_atlas: render {on ? "on (recording forced on)" : "off"}\n")
    } elif (what == "filter") {
        let filter = args.text("")
        if (filter != "linear" && filter != "nearest") {
            print("usage: residency_atlas filter nearest|linear\n")
            return
        }
        atlas_linear(filter == "linear")
        print("residency_atlas: filter {filter} (atlas repacked)\n")
    } elif (what == "preview") {
        let on = args.text("") != "off"
        atlas_preview(on)
        print("residency_atlas: preview {on ? "on" : "off"}\n")
    } elif (what == "stats") {
        atlas_log_stats()
        print("residency_atlas: stats written to log\n")
    } elif (what == "dump") {
        let file = args.text("residency_atlas.png")
        atlas_dump(file)
        print("residency_atlas: dumped to {file}\n")
    } else {
        print("usage: residency_atlas on [size] | off | render on|off | filter nearest|linear | preview [on|off] | stats | dump [file] | reset\n")
    }
}
