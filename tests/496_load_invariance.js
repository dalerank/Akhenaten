// Loading a map must not depend on what ran before it: load B, run some days; then load A, run some
// days and load B again, run the same days — both B runs must serialize to the same state, right after
// the load and after the days. A differing chunk is state that leaked from the previous session.
// Markers:
//   [test-marker] t496_load_invariant
//   [test-marker] t496_leak:<pair>:<stage>:<chunks>

var __t496_ok = false
var __t496_days_a = 40
var __t496_days_b = 20
var __t496_pairs = [
    { a: 'data/default.map', b: 'data/maps/m_000_nubt.map' },
    { a: 'data/maps/m_000_nubt.map', b: 'data/default.map' },
]

function t496_fail(msg) {
    __log_info_native('[test:496] FAIL: ' + msg)
    __test_signal_ready()
}

function t496_load(map, seed) {
    __test_crt_srand(seed)
    __test_libc_srand(seed)
    if (!test_reload_city_session(map)) {
        return false
    }
    __test_process_events()
    return true
}

function t496_run_days(days) {
    var ticks = days * 50
    return __test_run_ticks(ticks) == ticks
}

function t496_chunks(hash) {
    var out = {}
    var parts = hash.split(';')
    for (var i = 1; i < parts.length; i++) {
        var kv = parts[i].split('=')
        out[kv[0]] = kv[1]
    }
    return out
}

function t496_diff(a, b) {
    var ca = t496_chunks(a)
    var cb = t496_chunks(b)
    var names = []
    for (var k in ca) {
        if (ca[k] !== cb[k]) {
            names.push(k)
        }
    }
    return names.join(',')
}

function t496_snapshot() {
    return { digest: __test_state_digest(), chunks: __test_state_hash() }
}

// Returns { loaded, ran } snapshots of map B, or null on setup failure.
function t496_run_b(map) {
    if (!t496_load(map, 1)) {
        return null
    }
    var loaded = t496_snapshot()
    if (!t496_run_days(__t496_days_b)) {
        return null
    }
    return { loaded: loaded, ran: t496_snapshot() }
}

function t496_compare(label, stage, clean, now) {
    __log_info_native('[test:496] ' + label + ' ' + stage + ' ' + clean.digest + ' ' + now.digest)
    if (clean.digest == now.digest) {
        return ''
    }
    var diff = t496_diff(clean.chunks, now.chunks)
    __log_marker('t496_leak:' + label + ':' + stage + ':' + diff)
    return label + ' ' + stage + ' differs in ' + diff
}

function t496_check_pair(index, pair) {
    var label = 'pair' + index + '(' + pair.a + '->' + pair.b + ')'
    var clean = t496_run_b(pair.b)
    if (!clean) {
        return 'clean run of ' + pair.b
    }

    if (!t496_load(pair.a, 7)) {
        return 'load of ' + pair.a
    }
    __test_barracks_request_tower_sentry()
    if (!t496_run_days(__t496_days_a)) {
        return 'run of ' + pair.a
    }

    var dirty = t496_run_b(pair.b)
    if (!dirty) {
        return 'second run of ' + pair.b
    }
    return t496_compare(label, 'loaded', clean.loaded, dirty.loaded)
        || t496_compare(label, 'ran', clean.ran, dirty.ran)
}

function run_test() {
    __log_info_native('[test:496] load invariance')

    for (var i = 0; i < __t496_pairs.length; i++) {
        var err = t496_check_pair(i, __t496_pairs[i])
        if (err) {
            return t496_fail(err)
        }
    }

    __log_marker('t496_load_invariant')
    __t496_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __t496_ok && __test_find_inlog('[test-marker] t496_load_invariant')
}
