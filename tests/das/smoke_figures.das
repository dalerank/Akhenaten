require akhenaten

let MAP = "data/maps/m_000_nubt.map"
struct Config {
    hippo_count : int = 1000
    ticks : int = 100
    search_radius : int = 3
    action_idle : int = 18
    action_to_water : int = 19
    water_wait : int = 8
}

let config = Config()

function is_water(tile : int2) : bool {
    let terrain = map_terrain(tile)
    return (terrain & TERRAIN_WATER) != 0 && (terrain & TERRAIN_DIKE) == 0
}

function figure_tick(var f : Figure) {
    if (f.figure_type != FIGURE_HIPPO) {
        return
    }
    let wait = int(f.wait_ticks)
    if (wait > 0) {
        f.wait_ticks = int16(wait - 1)
        return
    }
    let tile = f.tile
    for (r in range(1, config.search_radius + 1)) {
        for (dy in range(-r, r + 1)) {
            for (dx in range(-r, r + 1)) {
                let t = tile + int2(dx, dy)
                if (is_water(t)) {
                    f.set_destination(t)
                    f.action_state = int16(config.action_to_water)
                    f.wait_ticks = int16(config.water_wait)
                    return
                }
            }
        }
    }
    f.action_state = int16(config.action_idle)
    f.wait_ticks = int16(4 + int(f.id) % 5)
}

function water_in_box(tile : int2) : bool {
    for (dy in range(-config.search_radius, config.search_radius + 1)) {
        for (dx in range(-config.search_radius, config.search_radius + 1)) {
            if (is_water(tile + int2(dx, dy))) {
                return true
            }
        }
    }
    return false
}

function in_box(center, tile : int2) : bool {
    let d = tile - center
    let r = config.search_radius
    return d.x >= -r && d.x <= r && d.y >= -r && d.y <= r
}

function check(f : Figure) : bool {
    let tile = f.tile
    let action = int(f.action_state)
    let wait = int(f.wait_ticks)
    if (wait < 0 || wait > config.water_wait) {
        return false
    }
    if (action == config.action_to_water) {
        let dest = f.destination
        return is_water(dest) && in_box(tile, dest)
    }
    return action == config.action_idle && !water_in_box(tile)
}

[export]
function main() : int {
    if (!load_map(MAP)) {
        print("could not load {MAP} (run from the repository root)\n")
        return 1
    }
    let size = map_size()
    var ids : array<int>
    for (i in range(config.hippo_count)) {
        let id = figure_spawn(FIGURE_HIPPO, int2(1 + (i * 7) % (size.x - 2), 1 + (i * 13) % (size.y - 2)))
        if (id != 0) {
            ids.push(id)
        }
    }
    print("spawned {length(ids)} of {config.hippo_count} hippos on a {size.x}x{size.y} map\n")
    if (length(ids) != config.hippo_count) {
        return 1
    }

    let t0 = ref_time_ticks()
    for (tick in range(config.ticks)) {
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
        } elif (int(f.action_state) == config.action_to_water) {
            to_water++
        }
    }
    let calls = config.ticks * length(ids)
    print("{length(ids)} hippos x {config.ticks} ticks in {usec} us ({usec * 1000 / calls} ns/figure tick)\n")
    print("{to_water} heading to water, {length(ids) - to_water - failed} idle, {failed} failed checks\n")
    return (failed == 0 && to_water > 0 && to_water < length(ids)) ? 0 : 1
}
