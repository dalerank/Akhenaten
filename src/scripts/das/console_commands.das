module console_commands

require game/city/mission_flow
require figures/frog
require figures/locust
require figures/walker_actions

function amount_or(var args : ConsoleArgs; fallback : int) : int {
    let amount = args.int(fallback)
    return amount <= 0 ? fallback : amount
}

[console_command]
function hello(var args : ConsoleArgs) {
    let name = args.text("World")
    print("Hello, {name}!\n")
}

[console_command]
function noble_spawn(var args : ConsoleArgs) {
    let count = amount_or(args, 10)
    var houses : array<int>
    for (id in range(1, MAX_BUILDINGS)) {
        var house = building_at(id)
        if (house != null && house.is_house && !house.is_vacant_lot && house.house_population > 0) {
            houses.push(id)
        }
    }
    let step = max(1, length(houses) / count)
    var i = 0
    while (i < length(houses)) {
        var house = building_at(houses[i])
        if (house.has_road_access) {
            house.create_roaming_figure(FigureType.nobles, int(NobleAction.roaming), BuildingSlot.service)
        }
        i += step
    }
}

[console_command]
function monument_clearprogress() {
    map_monuments_clear()
}

[console_command]
function locust_start_plague() {
    start_locust_plague()
    popup_message("message_plague_of_locusts")
    show_warning("Crop Busters")
}

[console_command]
function frog_plague() {
    start_ptah_frogs()
    popup_message("message_plague_of_frogs")
    show_warning("Frog Plague")
}

[console_command]
function add_grain(var args : ConsoleArgs) {
    cheat_add_resource(Resource.grain, amount_or(args, 100))
}

[console_command]
function add_pottery(var args : ConsoleArgs) {
    cheat_add_resource(Resource.pottery, amount_or(args, 100))
}

[console_command]
function add_papyrus(var args : ConsoleArgs) {
    cheat_add_resource(Resource.papyrus, amount_or(args, 100))
}

[console_command]
function add_chickpeas(var args : ConsoleArgs) {
    cheat_add_resource(Resource.chickpeas, amount_or(args, 100))
}

[console_command]
function add_gamemeat(var args : ConsoleArgs) {
    cheat_add_resource(Resource.gamemeat, amount_or(args, 100))
}

[console_command]
function add_stone(var args : ConsoleArgs) {
    cheat_add_resource(Resource.stone, amount_or(args, 100))
}

[console_command]
function add_limestone(var args : ConsoleArgs) {
    cheat_add_resource(Resource.limestone, amount_or(args, 100))
}

[console_command]
function add_granite(var args : ConsoleArgs) {
    cheat_add_resource(Resource.granite, amount_or(args, 100))
}

[console_command]
function add_wood(var args : ConsoleArgs) {
    cheat_add_resource(Resource.timber, amount_or(args, 100))
}

[console_command]
function add_sandstone(var args : ConsoleArgs) {
    cheat_add_resource(Resource.sandstone, amount_or(args, 100))
}

[console_command]
function add_weapons(var args : ConsoleArgs) {
    cheat_add_resource(Resource.weapons, amount_or(args, 100))
}

[console_command]
function add_copper(var args : ConsoleArgs) {
    cheat_add_resource(Resource.copper, amount_or(args, 100))
}

[console_command]
function farm_grow(var args : ConsoleArgs) {
    let amount = amount_or(args, 100)
    for (id in range(1, MAX_BUILDINGS)) {
        var farm = building_at(id)
        if (farm != null && farm.is_farm) {
            farm.progress = farm.progress + amount
        }
    }
}

function boost_incomplete_tiles(var monument : Building; limit : int) : int {
    if (monument.monument_phase == -1) {
        return 0
    }
    var bumped = 0
    var done = false
    var part_id = int(monument.id)
    for (guard in range(128)) {
        var part = building_at(part_id)
        if (part == null) {
            break
        }
        let origin = part.tile
        for (dx in range(part.size)) {
            for (dy in range(part.size)) {
                if (done || (limit > 0 && bumped >= limit)) {
                    done = true
                    continue
                }
                let tile = origin + int2(dx, dy)
                let incomplete = tile.monument_progress() < 200
                if (limit > 0 && !incomplete) {
                    continue
                }
                if (incomplete) {
                    bumped++
                }
                monument.set_tile_progress(tile, 200)
            }
        }
        part_id = int(part.next_part_building_id)
        if (part_id == 0) {
            break
        }
    }
    let left = limit > 0 ? limit - bumped : 0
    if (limit <= 0 || left > 0) {
        bumped += monument.boost_engine_blocks(left)
    }
    return bumped
}

[console_command]
function monument_up(var args : ConsoleArgs) {
    var amount = args.int(0)
    if (amount < 0) {
        amount = 0
    }
    var remaining = amount
    for (id in range(1, MAX_BUILDINGS)) {
        var monument = building_at(id)
        if (monument == null || !monument.is_monument || int(monument.prev_part_building_id) != 0) {
            continue
        }
        if (monument.monument_phase == -1) {
            continue
        }
        let bumped = boost_incomplete_tiles(*monument, amount > 0 ? remaining : 0)
        if (amount > 0) {
            remaining -= bumped
            if (remaining <= 0) {
                break
            }
        }
    }
}

[console_command]
function pyramid_show_ramps(var args : ConsoleArgs) {
    let raw = args.text("1")
    let enable = !(raw == "0" || raw == "off" || raw == "false")
    for (id in range(1, MAX_BUILDINGS)) {
        var monument = building_at(id)
        if (monument != null && monument.is_monument && int(monument.prev_part_building_id) == 0) {
            monument.pyramid_force_show_ramps(enable)
        }
    }
}

[console_command]
function collapse_no() {
    for (id in range(1, MAX_BUILDINGS)) {
        var b = building_at(id)
        if (b != null) {
            b.add_collapse_damage(-int(b.collapse_risk))
        }
    }
}

[console_command]
function damage_no() {
    for (id in range(1, MAX_BUILDINGS)) {
        var b = building_at(id)
        if (b != null) {
            b.add_structure_damage(-int(b.structure_damage))
        }
    }
}

[console_command]
function fire_no() {
    for (id in range(1, MAX_BUILDINGS)) {
        var b = building_at(id)
        if (b != null) {
            b.add_fire_damage(-int(b.fire_risk))
        }
    }
}

[console_command]
function fire_start(var args : ConsoleArgs) {
    let count = amount_or(args, 1)
    for (i in range(count)) {
        var b = building_at(random_building_id())
        if (b != null) {
            b.destroy_by_fire()
        }
    }
}

[console_command]
function collapse_random_buildings(var args : ConsoleArgs) {
    let count = amount_or(args, 10)
    for (i in range(count)) {
        var b = building_at(random_building_id())
        if (b != null) {
            b.add_collapse_damage(2000)
        }
    }
}

[console_command]
function test_request_pottery(var args : ConsoleArgs) {
    var amount = args.int(0)
    if (amount <= 0) {
        amount = 0
    }
    create_good_request(1, Resource.pottery, amount, 12)
}

[console_command]
function update_mission_next(var args : ConsoleArgs) {
    open_mission_fork(args.int(0))
}

[console_command]
function show_mission_won() {
    show_window("window_mission_won")
}

[console_command]
function show_warning(var args : ConsoleArgs) {
    let first = args.text("")
    let more = args.rest()
    let force = first == "force"
    let given = force || more == "" ? more : "{first} {more}"
    let text = given != "" ? given : force || first == "" ? "Test warning" : first
    if (force) {
        show_warning(text)
    } else {
        add_warning(text)
    }
}

[console_command]
function show_victory_dialog() {
    city_victory().state = VictoryState.won
    show_window("window_victory_dialog")
}

[console_command]
function show_video(var args : ConsoleArgs) {
    let first = args.text("")
    if (first == "" || starts_with(first, "message_")) {
        show_city_message(first == "" ? "message_illness_video" : first, -1, 1250, 0, 0, 0)
        return
    }
    let width = amount_or(args, 400)
    let height = amount_or(args, 292)
    show_video_window(first, width, height)
}

[console_command]
function show_dialog_video(var args : ConsoleArgs) {
    let path = args.text("BINKS/High/Intro_big.bik")
    let title = args.text(path)
    show_message_video(path, title)
}

[console_command]
function show_intro_video() {
    intro_video_show()
}

[console_command]
function victory() {
    city_victory().force_win = true
}

[console_command]
function defeat() {
    city_victory().force_lost = true
}

[console_command]
function addmoney(var args : ConsoleArgs) {
    cheat_add_money(amount_or(args, 100))
    show_warning("Added money")
}

[console_command]
function unlock_buildings() {
    building_menu_update("enable_all")
    show_warning("All buildings unlocked")
}

[console_command]
function crashme() {
    debug_crash()
}

[console_command]
function killfishboats() {
    for (id in range(1, MAX_FIGURES)) {
        let boat = figure_view(id)
        if (boat.valid && boat.figure_type == FigureType.fishing_boat) {
            get_figure(id).poof()
        }
    }
}
