require akhenaten

let MAP = "data/maps/m_000_nubt.map"
let HIPPO_COUNT = 1000
let TICKS = 100
let SEARCH_RADIUS = 3
let ACTION_IDLE = 18
let ACTION_TO_WATER = 19
let WATER_WAIT = 8

function is_water(tile : int2) : bool {
    let terrain = map_terrain(tile)
    return (terrain & TERRAIN_WATER) != 0 && (terrain & TERRAIN_DIKE) == 0
}

function figure_tick(var f : Figure) {
    if (figure_type(f) != FIGURE_HIPPO) {
        return
    }
    let wait = int(f.wait_ticks)
    if (wait > 0) {
        f.wait_ticks = int16(wait - 1)
        return
    }
    let tile = figure_tile(f)
    for (r in range(1, SEARCH_RADIUS + 1)) {
        for (dy in range(-r, r + 1)) {
            for (dx in range(-r, r + 1)) {
                let t = tile + int2(dx, dy)
                if (is_water(t)) {
                    figure_set_destination(f, t)
                    f.action_state = int16(ACTION_TO_WATER)
                    f.wait_ticks = int16(WATER_WAIT)
                    return
                }
            }
        }
    }
    f.action_state = int16(ACTION_IDLE)
    f.wait_ticks = int16(4 + int(f.id) % 5)
}

function water_in_box(tile : int2) : bool {
    for (dy in range(-SEARCH_RADIUS, SEARCH_RADIUS + 1)) {
        for (dx in range(-SEARCH_RADIUS, SEARCH_RADIUS + 1)) {
            if (is_water(tile + int2(dx, dy))) {
                return true
            }
        }
    }
    return false
}

function in_box(center, tile : int2) : bool {
    let d = tile - center
    return d.x >= -SEARCH_RADIUS && d.x <= SEARCH_RADIUS && d.y >= -SEARCH_RADIUS && d.y <= SEARCH_RADIUS
}

function check(f : Figure) : bool {
    let tile = figure_tile(f)
    let action = int(f.action_state)
    let wait = int(f.wait_ticks)
    if (wait < 0 || wait > WATER_WAIT) {
        return false
    }
    if (action == ACTION_TO_WATER) {
        let dest = figure_destination(f)
        return is_water(dest) && in_box(tile, dest)
    }
    return action == ACTION_IDLE && !water_in_box(tile)
}

[export]
function main() : int {
    if (!load_map(MAP)) {
        print("could not load {MAP} (run from the repository root)\n")
        return 1
    }
    let size = map_size()
    var ids : array<int>
    for (i in range(HIPPO_COUNT)) {
        let id = figure_spawn(FIGURE_HIPPO, int2(1 + (i * 7) % (size.x - 2), 1 + (i * 13) % (size.y - 2)))
        if (id != 0) {
            ids |> push(id)
        }
    }
    print("spawned {length(ids)} of {HIPPO_COUNT} hippos on a {size.x}x{size.y} map\n")
    if (length(ids) != HIPPO_COUNT) {
        return 1
    }

    let t0 = ref_time_ticks()
    for (tick in range(TICKS)) {
        for (id in ids) {
            var f = figure_at(id)
            if (f != null) {
                figure_tick(*f)
            }
        }
    }
    let usec = get_time_usec(t0)

    var to_water = 0
    var failed = 0
    for (id in ids) {
        let f = figure_at(id)
        if (f == null || !check(*f)) {
            failed++
        } elif (int((*f).action_state) == ACTION_TO_WATER) {
            to_water++
        }
    }
    let calls = TICKS * length(ids)
    print("{length(ids)} hippos x {TICKS} ticks in {usec} us ({usec * 1000 / calls} ns/figure tick)\n")
    print("{to_water} heading to water, {length(ids) - to_water - failed} idle, {failed} failed checks\n")
    return (failed == 0 && to_water > 0 && to_water < length(ids)) ? 0 : 1
}
