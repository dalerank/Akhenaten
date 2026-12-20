require daslib/jobque_boost

let MAP = "data/maps/m_000_nubt.map"
struct Config {
    hippo_count : int = 1000
    ticks : int = 100
    threads : int = 4
    search_radius : int = 3
    action_idle : int = 18
    action_to_water : int = 19
    step_wait : int = 1
}

let config = Config()

struct Move {
    id : int
    to : int2
}

struct MoveBatch {
    moves : array<Move>
}

struct FigureSnapshot {
    id : int
    action : int
    wait : int
    dest : int2
    tile : int2
}

function is_water(tile : int2) : bool {
    let terrain = map_terrain(tile)
    return (terrain & TERRAIN_WATER) != 0 && (terrain & TERRAIN_DIKE) == 0
}

function sgn(x : int) : int {
    return x > 0 ? 1 : (x < 0 ? -1 : 0)
}

function other_hippo_on(tile : int2; self_id : int) : bool {
    var id = map_figure_at(tile)
    var steps = 0
    while (id != 0 && steps < MAX_FIGURES) {
        let view = figure_view(id)
        if (view == null) {
            return false
        }
        if (view.id != self_id && view.alive && view.figure_type == FigureType.hippo) {
            return true
        }
        id = view.next_on_tile
        steps++
    }
    return false
}

function hippo_decide(var f : Figure; var moves : array<Move>) {
    if (f.figure_type != FigureType.hippo) {
        return
    }
    let wait = int(f.wait_ticks)
    if (wait > 0) {
        f.wait_ticks = int16(wait - 1)
        return
    }
    let tile = f.tile
    if (int(f.action_state) == config.action_to_water) {
        let dest = f.destination
        if (tile == dest) {
            f.action_state = int16(config.action_idle)
            f.wait_ticks = int16(4 + int(f.id) % 5)
            return
        }
        moves.push(Move(id = int(f.id), to = tile + int2(sgn(dest.x - tile.x), sgn(dest.y - tile.y))))
        f.wait_ticks = int16(config.step_wait)
        return
    }
    for (r in range(1, config.search_radius + 1)) {
        for (dy in range(-r, r + 1)) {
            for (dx in range(-r, r + 1)) {
                let t = tile + int2(dx, dy)
                if (is_water(t) && !other_hippo_on(t, int(f.id))) {
                    f.set_destination(t)
                    f.action_state = int16(config.action_to_water)
                    f.wait_ticks = int16(0)
                    return
                }
            }
        }
    }
    f.action_state = int16(config.action_idle)
    f.wait_ticks = int16(4 + int(f.id) % 5)
}

function apply_moves(var moves : array<Move>) : int {
    sort(moves) $(a, b) {
        return a.id < b.id
    }
    for (m in moves) {
        var f = figure_at(m.id)
        if (f != null) {
            f.set_tile(m.to)
        }
    }
    return length(moves)
}

function tick_threaded(ids : array<int>) : int {
    var moves : array<Move>
    let n = length(ids)
    with_channel(config.threads) $(ch) {
        for (t in range(config.threads)) {
            let first = n * t / config.threads
            let last = n * (t + 1) / config.threads
            new_thread() @capture(:= ids, = first, = last, = ch) {
                var batch : MoveBatch
                for (i in range(first, last)) {
                    var f = figure_at(ids[i])
                    if (f != null) {
                        hippo_decide(*f, batch.moves)
                    }
                }
                ch.push_clone(batch)
                ch.notify_and_release()
            }
        }
        ch.for_each_clone() $(batch : MoveBatch#) {
            for (m in batch.moves) {
                moves.push(Move(id = m.id, to = m.to))
            }
        }
        ch.join()
    }
    return apply_moves(moves)
}

function tick_single(ids : array<int>) : int {
    var moves : array<Move>
    for (id in ids) {
        var f = figure_at(id)
        if (f != null) {
            hippo_decide(*f, moves)
        }
    }
    return apply_moves(moves)
}

function spawn_empty_threads() {
    with_channel(config.threads) $(ch) {
        for (t in range(config.threads)) {
            new_thread() @capture(= ch) {
                ch.notify_and_release()
            }
        }
        ch.join()
    }
}

function snapshot(ids : array<int>) : array<FigureSnapshot> {
    var result : array<FigureSnapshot>
    for (id in ids) {
        let f = figure_at(id)
        if (f != null) {
            result.push(FigureSnapshot(id = id, action = int(f.action_state), wait = int(f.wait_ticks),
                dest = f.destination, tile = f.tile))
        }
    }
    return <- result
}

function restore(states : array<FigureSnapshot>) {
    for (s in states) {
        var f = figure_at(s.id)
        if (f != null) {
            if (f.tile != s.tile) {
                f.set_tile(s.tile)
            }
            f.action_state = int16(s.action)
            f.wait_ticks = int16(s.wait)
            f.set_destination(s.dest)
        }
    }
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
        let id = figure_spawn(FigureType.hippo, int2(1 + (i * 7) % (size.x - 2), 1 + (i * 13) % (size.y - 2)))
        if (id != 0) {
            ids.push(id)
        }
    }
    print("spawned {length(ids)} of {config.hippo_count} hippos on a {size.x}x{size.y} map\n")
    if (length(ids) != config.hippo_count) {
        return 1
    }
    let initial <- snapshot(ids)

    var threaded_usec = 0
    var spawn_usec = 0
    var threaded_moves = 0
    with_job_que() {
        var t0 = ref_time_ticks()
        for (tick in range(config.ticks)) {
            threaded_moves += tick_threaded(ids)
        }
        threaded_usec = get_time_usec(t0)

        t0 = ref_time_ticks()
        for (tick in range(config.ticks)) {
            spawn_empty_threads()
        }
        spawn_usec = get_time_usec(t0)
    }
    let threaded <- snapshot(ids)

    restore(initial)
    var single_moves = 0
    let t1 = ref_time_ticks()
    for (tick in range(config.ticks)) {
        single_moves += tick_single(ids)
    }
    let single_usec = get_time_usec(t1)
    let single <- snapshot(ids)

    var mismatches = 0
    var moved = 0
    for (a, b, s in threaded, single, initial) {
        if (a.id != b.id || a.action != b.action || a.wait != b.wait || a.dest != b.dest || a.tile != b.tile) {
            mismatches++
        }
        if (a.tile != s.tile) {
            moved++
        }
    }
    print("{config.ticks} ticks x {length(ids)} hippos: {config.threads} threads {threaded_usec} us, single thread {single_usec} us, spawning {config.threads} empty threads per tick {spawn_usec} us\n")
    print("{threaded_moves} moves applied ({single_moves} single-threaded), {moved} hippos off their start tile, {mismatches} mismatches between threaded and single-threaded\n")
    let ok = mismatches == 0 && length(threaded) == length(single) && threaded_moves == single_moves && moved > 0
    return ok ? 0 : 1
}
