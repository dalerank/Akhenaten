module console_floods

require math
require strings

let MONTH_NAMES = fixed_array("JAN", "FEB", "MAR", "APR", "MAY", "JUN", "JUL", "AUG", "SEP", "OCT", "NOV", "DEC")
let MID_MONTH = "MID_"
let CYCLES_IN_MONTH = 32

let CYCLES_IN_SEASON = 1.05
let FIRST_CYCLE = 14.5
let MAX_SEASON = 255

function calendar_cycle(token : string) : int {
    if (token == "") {
        return -1
    }
    let name = to_upper(token)
    let is_middle = starts_with(name, MID_MONTH)
    let month = find_index(MONTH_NAMES, is_middle ? slice(name, length(MID_MONTH)) : name)
    if (month < 0) {
        return to_int(token)
    }
    return month * CYCLES_IN_MONTH + (is_middle ? CYCLES_IN_MONTH / 2 : 0)
}

[console_command]
function startflood(var args : ConsoleArgs) {
    let amount = args.text("0")
    if (amount == "+") {
        floods().force_inundation++
    } elif (amount == "-") {
        floods().force_inundation--
    } else {
        floods().force_inundation = to_int(amount)
    }
}

[console_command]
function set_flood_start(var args : ConsoleArgs) {
    let cycle = calendar_cycle(args.text(""))
    if (cycle < 0) {
        return
    }
    let season = clamp(int(ceil((float(cycle) - FIRST_CYCLE) / CYCLES_IN_SEASON)), 0, MAX_SEASON)
    floods().season_initial = season
    floods().season = season
}

[console_command]
function set_flood_end(var args : ConsoleArgs) {
    let cycle = calendar_cycle(args.text(""))
    if (cycle < 0) {
        return
    }
    let duration = max(0, cycle - flood_start_cycle() - floods().floodplain_width * 2)
    floods().duration_initial = duration
    floods().duration = duration
}

[console_command]
function set_flood_reset() {
    floods().season_initial = floods().season_default
    floods().season = floods().season_default
    floods().duration_initial = floods().duration_default
    floods().duration = floods().duration_default
}

[console_command]
function flood_dump() {
    let f & = unsafe(floods())
    let first = flood_start_cycle()
    let last = flood_end_cycle()
    print("[flood_dump] season={f.season} (init={f.season_initial} default={f.season_default})  duration={f.duration} (init={f.duration_initial} default={f.duration_default})\n")
    print("[flood_dump] floodplain_width={f.floodplain_width}  start_cycle={first}  end_cycle={last}  total_flood={last - first} cycles\n")
    print("[flood_dump] quality_current={f.quality_current}  quality_last={f.quality_last}  quality_next={f.quality_next}  flooding_period={flood_period():.1f}\n")
    print("[flood_dump] state={city().floods_state}  current_cycle={flood_cycle()}  flood_progress={f.flood_progress}/{f.flood_progress_target}\n")
}
