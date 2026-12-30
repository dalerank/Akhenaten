require tests/state_hash

let NUBT_MAP_FILE = "data/maps/m_000_nubt.map"

function state_of_map(path : string) : string {
    test_crt_srand(1)
    test_libc_srand(1)
    test_reload_city_session(path)
    test_process_events()
    return test_state_hash()
}

function fill_undo_copies() {
    test_set_treasury(10000)
    for (x in range(4)) {
        let tile = map_center() + int2(x, -6)
        map_canal_set(tile, 3)
        map_sprite_animation_set(tile, 5)
    }
    check(test_building_place(BuildingType.work_camp) != 0, "the work camp is placed")
}

[export]
function run_test() {
    let clean = state_of_map(NUBT_MAP_FILE)
    state_of_map(DEFAULT_MAP)
    fill_undo_copies()
    check_same_state(clean, state_of_map(NUBT_MAP_FILE), "a load after another city")
}
