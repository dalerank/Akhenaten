require tests/integral_test

// Auto-cycle temples and shrines (Enhanced, gameui_auto_cycle_temples, default off), Augustus style: after each
// placed temple the planner switches to the next god's temple (shrines likewise), skipping gods the scenario
// does not allow; the rotate and look keys step the same cycle. Off: the planner keeps the god the player picked.

let AUTO_CYCLE = "gameui_auto_cycle_temples"
let TEMPLE_SIZE = 4
let SHRINE_SIZE = 2

enum Key {
    none
    rotate
    look
}

function press(key : Key) {
    if (key == Key.rotate) {
        emit(event_rotate_building(value = 1))
    } elif (key == Key.look) {
        emit(event_change_building_variant(value = 1))
    }
    test_process_events()
}

function check_row(size : int; keys : array<Key>; want : array<BuildingType>; what : string) {
    let tiles <- construct_row_tiles(want[0], size, 6, length(keys))
    check(test_planner_enter_build_mode(want[0]), "{what}: the build mode")
    for (tile, key, kind, i in tiles, keys, want, count()) {
        press(key)
        check(planner_accepts(tile), "{what}: the tile {tile} is free")
        check_equal(building_type(construct(tile, tile)), int(kind), "{what}: the building {i}")
    }
    check_equal(city_planner_build_type(), want[length(want) - 1], "{what}: the next building of the planner")
    test_planner_exit_build_mode()
}

[export]
function run_test() {
    check(!game_feature_default_bool(AUTO_CYCLE), "the auto-cycle is off by default")
    test_reload_city_session()
    test_set_treasury(100000)
    for (kind in fixed_array(BuildingType.temple_osiris, BuildingType.temple_ra, BuildingType.temple_seth,
        BuildingType.temple_bast, BuildingType.shrine_osiris, BuildingType.shrine_ra, BuildingType.shrine_ptah,
        BuildingType.shrine_seth, BuildingType.shrine_bast)) {
        allow_building(kind)
    }
    scenario_building_allow(int(BuildingType.temple_ptah), false)
    set_feature("gameui_rotate_manually", false)

    set_feature(AUTO_CYCLE, false)
    check_row(TEMPLE_SIZE, [Key.none, Key.none, Key.none],
        [BuildingType.temple_osiris, BuildingType.temple_osiris, BuildingType.temple_osiris,
            BuildingType.temple_osiris], "off")

    set_feature(AUTO_CYCLE, true)
    check_row(TEMPLE_SIZE, [Key.none, Key.none, Key.none, Key.none, Key.none],
        [BuildingType.temple_osiris, BuildingType.temple_ra, BuildingType.temple_seth, BuildingType.temple_bast,
            BuildingType.temple_osiris, BuildingType.temple_ra], "temples without Ptah")
    check_row(SHRINE_SIZE, [Key.none, Key.rotate, Key.look, Key.none],
        [BuildingType.shrine_osiris, BuildingType.shrine_ptah, BuildingType.shrine_bast, BuildingType.shrine_osiris,
            BuildingType.shrine_ra], "shrines with keys")

    check(test_planner_enter_build_mode(BuildingType.temple_complex_osiris), "the build mode of a temple complex")
    press(Key.look)
    press(Key.rotate)
    check_equal(city_planner_build_type(), BuildingType.temple_complex_osiris, "a temple complex keeps its god")
    test_planner_exit_build_mode()
}
