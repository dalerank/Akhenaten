module game_tools

require daslib/json_boost
require daslib/strings_boost
require engine_natives
require mcp_natives
require private_natives
require game/script_events
require tool_table public

let MOST_STEP_TICKS = 20000
let MOST_STEP_MS = 20000
let SPEED_OPTION = "gameopt_game_speed"
let SAVE_PREFIX = "mcp_"

struct GameStatus {
    version : string
    city_open : bool
    editor_open : bool
    scenario : string
    player : string
    year : int
    month : int
    day : int
    tick : int
    paused : bool
    speed_percent : int
    window : string
    ironwill : bool
    map_size : int2
    treasury : int
    population : int
}

struct StepResult {
    ticks_done : int
    stopped_early : bool
    window : string
    year : int
    month : int
    day : int
    treasury : int
    population : int
}

function game_status(args : Arguments) : ToolReply {
    var status = GameStatus(version = game_version(), city_open = game_session_active(), editor_open = editor_is_active(),
        paused = game_paused(), speed_percent = int(game_option(SPEED_OPTION)), window = game_window_get_id())
    if (status.city_open) {
        status.scenario = scenario_name()
        status.player = city_player_name()
        status.year = int(game_time().year)
        status.month = int(game_time().month) + 1
        status.day = int(game_time().day) + 1
        status.tick = game_simtime_absolute_tick(true)
        status.ironwill = game_feature.gameopt_ironwill
        status.map_size = map_size()
        status.treasury = city_finance_treasury()
        status.population = population().current
    }
    return answer(status)
}

function game_pause(args : Arguments) : ToolReply {
    game_set_paused(args.flag("paused"))
    return done(game_paused() ? "the game is paused" : "the game runs")
}

function game_speed(args : Arguments) : ToolReply {
    set_game_option(SPEED_OPTION, float(args.integer("percent")))
    emit(event_update_game_tick_timer(reserved = 0))
    return done("the speed is {int(game_option(SPEED_OPTION))}%")
}

function game_step(args : Arguments) : ToolReply {
    let ticks = args.integer("ticks", args.integer("days", 1) * TICKS_IN_DAY)
    let ticks_done = run_ticks(ticks, MOST_STEP_MS)
    return answer(StepResult(ticks_done = ticks_done, stopped_early = ticks_done < ticks,
        window = game_window_get_id(), year = int(game_time().year), month = int(game_time().month) + 1, day = int(game_time().day) + 1, treasury = city_finance_treasury(),
        population = population().current))
}

function camera_goto(args : Arguments) : ToolReply {
    let tile = args.tile()
    if (!on_map(Tile(tile.x, tile.y))) {
        return refuse("the tile {tile.x}, {tile.y} is outside the map")
    }
    city_camera_go_to(tile)
    return done("the camera shows the tile {tile.x}, {tile.y}")
}

function screenshot(args : Arguments) : ToolReply {
    let image = screen_png(INT_MAX)
    return empty(image) ? refuse("the screen has no picture now") : ToolReply(image = image)
}

function console_command(args : Arguments) : ToolReply {
    let output = console_run(args.text("command"))
    return done(empty(output) ? "done, the command printed nothing" : output)
}

function log_tail(args : Arguments) : ToolReply {
    let lines = args.integer("lines", 50)
    return done(args.flag("errors_only") ? game_recent_log_errors(lines) : game_recent_log_tail(lines))
}

function is_plain_name(name : string) : bool {
    for (letter in name) {
        if (!is_alnum(letter) && letter != '_' && letter != '-') {
            return false
        }
    }
    return !empty(name)
}

function saved_game(args : Arguments) : string {
    return "{SAVE_PREFIX}{args.text("name")}.svx"
}

function game_save(args : Arguments) : ToolReply {
    if (!is_plain_name(args.text("name"))) {
        return refuse("the name may have only letters, digits, _ and -")
    }
    let file = saved_game(args)
    return game_write_savegame(file) ? done("saved as {file}") : refuse("{file} was not written")
}

function game_load(args : Arguments) : ToolReply {
    let file = "Save/{dynasty_name()}/{saved_game(args)}"
    if (!is_plain_name(args.text("name")) || !game_file_exists(file)) {
        return refuse("there is no saved game {file}")
    }
    return game_load_savegame(file) ? done("loaded {file}") : refuse("{file} was not loaded")
}

function add_game_tools(var tools : ToolTable) {
    tools {
        Tool game_status {
            about = "The state of the game: is a city open, the date (a year before our era is negative), pause, speed, treasury, population and the open window: window_city is the city itself, any other lies over it on a screenshot and may wait for the player. Call it first."
            run = @@game_status
        }

        Tool game_pause {
            about = "Pauses the game or lets it run on. game_step works in a paused game too."
            city = true
            changes = true
            run = @@game_pause
            Argument paused {
                kind = ArgumentKind.flag
                about = "true pauses, false lets the game run"
                required = true
            }
        }

        Tool game_speed {
            about = "Sets the game speed in percent, 100 is the usual full speed."
            changes = true
            run = @@game_speed
            Argument percent {
                kind = ArgumentKind.integer
                about = "the speed, best a multiple of 10 up to 100 and of 100 above it"
                required = true
                least = 10
                most = 1000
            }
        }

        Tool game_step {
            about = "Runs the simulation at once, as fast as the computer can, and returns when it is done. Works in a paused game. A call ends after 20 seconds even when some of the ticks are left (stopped_early)."
            city = true
            changes = true
            run = @@game_step
            Argument days {
                kind = ArgumentKind.integer
                about = "how many days to run, 1 when neither days nor ticks are given; a month has 16 days"
                least = 1
                most = MOST_STEP_TICKS / TICKS_IN_DAY
            }
            Argument ticks {
                kind = ArgumentKind.integer
                about = "how many ticks to run instead of days, 50 ticks are a day"
                least = 1
                most = MOST_STEP_TICKS
            }
        }

        Tool camera_goto {
            about = "Moves the camera to a tile, for a screenshot of that place."
            city = true
            changes = true
            run = @@camera_goto
            Argument x { kind = ArgumentKind.integer; about = "x of the tile"; required = true }
            Argument y { kind = ArgumentKind.integer; about = "y of the tile"; required = true }
        }

        Tool screenshot {
            about = "The picture of the game window as the player sees it, a PNG."
            run = @@screenshot
        }

        Tool console_run {
            about = "Runs a command of the developer console (many of them are cheats) and returns what it printed. cmds lists the commands, cvars the variables."
            changes = true
            run = @@console_command
            Argument command {
                about = "the line, a command and its arguments: addmoney 500"
                required = true
            }
        }

        Tool log_tail {
            about = "The last lines of the game log."
            run = @@log_tail
            Argument lines {
                kind = ArgumentKind.integer
                about = "how many lines, 50 when it is not given"
                least = 1
                most = 200
            }
            Argument errors_only {
                kind = ArgumentKind.flag
                about = "true leaves only the errors"
            }
        }

        Tool game_save {
            about = "Saves the city into the folder of the player as mcp_NAME.svx, an older file of this name is replaced."
            city = true
            changes = true
            run = @@game_save
            Argument name { about = "letters, digits, _ and -"; required = true }
        }

        Tool game_load {
            about = "Loads a city that game_save has written. What was not saved in the open city is lost."
            changes = true
            run = @@game_load
            Argument name { about = "the name given to game_save"; required = true }
        }
    }
}
