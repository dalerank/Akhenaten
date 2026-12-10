// Loading a map clears the grids that only a previous session filled: the undo backups of the canal and
// sprite grids are copied when a building is placed and are part of the save, so after A (canal and
// sprite values set, a building placed) loading B must serialize exactly like a clean load of B.
// Markers:
//   [test-marker] t497_backups_cleared
//   [test-marker] t497_leak:<chunks>

var __t497_ok = false
var __t497_map_a = 'data/default.map'
var __t497_map_b = 'data/maps/m_000_nubt.map'

function t497_fail(msg) {
    __log_info_native('[test:497] FAIL: ' + msg)
    __test_signal_ready()
}

function t497_load(map) {
    __test_crt_srand(1)
    __test_libc_srand(1)
    if (!test_reload_city_session(map)) {
        return false
    }
    __test_process_events()
    return true
}

function t497_chunks(hash) {
    var out = {}
    var parts = hash.split(';')
    for (var i = 1; i < parts.length; i++) {
        var kv = parts[i].split('=')
        out[kv[0]] = kv[1]
    }
    return out
}

function t497_diff(a, b) {
    var ca = t497_chunks(a)
    var cb = t497_chunks(b)
    var names = []
    for (var k in ca) {
        if (ca[k] !== cb[k]) {
            names.push(k)
        }
    }
    return names.join(',')
}

function t497_fill_backups() {
    __test_set_treasury(10000)
    var cx = (__scenario_map.width / 2) | 0
    var cy = (__scenario_map.height / 2) | 0
    for (var dx = 0; dx < 4; dx++) {
        var tile = { x: cx + dx, y: cy - 6 }
        __map_canal_set(tile, 3)
        __map_sprite_animation_set(tile, 5)
    }
    return test_building_place(BUILDING_WORK_CAMP, -1, -1) > 0
}

function run_test() {
    __log_info_native('[test:497] load clears undo backup grids')

    if (!t497_load(__t497_map_b)) {
        return t497_fail('clean load of ' + __t497_map_b)
    }
    var clean = __test_state_hash()

    if (!t497_load(__t497_map_a)) {
        return t497_fail('load of ' + __t497_map_a)
    }
    if (!t497_fill_backups()) {
        return t497_fail('no building placed on ' + __t497_map_a)
    }

    if (!t497_load(__t497_map_b)) {
        return t497_fail('second load of ' + __t497_map_b)
    }
    var dirty = __test_state_hash()

    var diff = t497_diff(clean, dirty)
    if (diff) {
        __log_marker('t497_leak:' + diff)
        return t497_fail(__t497_map_b + ' after ' + __t497_map_a + ' differs in ' + diff)
    }

    __log_marker('t497_backups_cleared')
    __t497_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __t497_ok && __test_find_inlog('[test-marker] t497_backups_cleared')
}
