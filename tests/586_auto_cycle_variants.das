require tests/integral_test
require game/buildings/statue

// Auto-cycle building looks (Enhanced, gameui_auto_cycle_variants, default off): every statue placed in one
// build session takes the next look the variant step gives; the rotate key moves the cycle along by hand.
// Off: every statue of a row keeps the same look.

let AUTO_CYCLE = "gameui_auto_cycle_variants"
let REMAKE_LOOKS = "gameplay_change_statue_variants"
let OG_LOOKS = 4
let REMAKE_LOOKS_COUNT = 5
let NEVER = -1

struct PlacedStatue {
    look : int
    facing : int
}

function place_row(kind : BuildingType; count : int; rotate_before : int = NEVER) : array<PlacedStatue> {
    let tiles <- construct_row_tiles(kind, 2, 10, count)
    var row : array<PlacedStatue>
    check(test_planner_enter_build_mode(kind), "the build mode of {kind}")
    for (tile, i in tiles, count()) {
        if (i == rotate_before) {
            emit(event_rotate_building(value = 1))
            test_process_events()
        }
        check(planner_accepts(tile), "the tile {tile} is free")
        let id = construct_at(kind, tile)
        check(id != 0, "the statue {i} is placed")
        row.push(PlacedStatue(look = statue_style(id),
            facing = test_building_property_int(id, "orientation")))
    }
    test_planner_exit_build_mode()
    return <- row
}

[export]
function run_test() {
    check(!game_feature_default_bool(AUTO_CYCLE), "the auto-cycle is off by default")
    test_reload_city_session()
    test_set_treasury(100000)

    set_feature(REMAKE_LOOKS, false)
    set_feature(AUTO_CYCLE, false)
    let off <- place_row(BuildingType.small_statue, 4)
    for (statue, i in off, count()) {
        check_equal(statue.look, off[0].look, "off: the look of the statue {i}")
        check_equal(statue.facing, off[0].facing, "off: the facing of the statue {i}")
    }

    set_feature(AUTO_CYCLE, true)
    let og <- place_row(BuildingType.small_statue, OG_LOOKS + 2, OG_LOOKS + 1)
    for (i in range(OG_LOOKS)) {
        check_equal(og[i].look, i, "OG looks: the look of the statue {i}")
        check_equal(og[i].facing, og[0].facing, "OG looks: the facing of the statue {i}")
    }
    check_equal(og[OG_LOOKS].look, 0, "OG looks: the fifth statue starts again")
    check_not_equal(og[OG_LOOKS].facing, og[0].facing, "OG looks: the fifth statue has the next facing")
    check_equal(og[OG_LOOKS + 1].look, 2, "OG looks: the rotate key skips one look")
    check_equal(og[OG_LOOKS + 1].facing, og[OG_LOOKS].facing, "OG looks: the rotate key keeps the facing")

    set_feature(REMAKE_LOOKS, true)
    let remake <- place_row(BuildingType.small_statue, REMAKE_LOOKS_COUNT + 1)
    for (i in range(1, REMAKE_LOOKS_COUNT + 1)) {
        check_equal(remake[i].look, (remake[i - 1].look + 1) % REMAKE_LOOKS_COUNT, "remake looks: the statue {i}")
    }

    set_feature(REMAKE_LOOKS, false)
    let medium <- place_row(BuildingType.medium_statue, 2)
    check_equal(medium[1].look, (medium[0].look + 1) % OG_LOOKS, "the second medium statue")
}
