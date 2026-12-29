require tests/monuments

let SAVE = "290_parts"

function place_filled(kind : BuildingType; tile : int2; seed : int) : array<int> {
    let monument = place_in_block_phase(kind, tile)
    building_at(monument).boost_engine_blocks(3)
    var parts <- monument_parts(monument)
    for (part, i in parts, count(seed)) {
        test_monument_part_fill(part, i)
    }
    return <- parts
}

function part_states(parts : array<int>) : array<string> {
    return <- [for (part in parts); string(test_monument_part_state(part))]
}

[export]
function run_test() {
    start_monument_city()
    var parts <- place_filled(BuildingType.small_stepped_pyramid, map_center() - int2(14, 0), 1)
    check_equal(length(parts), 16, "the parts of the pyramid")
    var mastaba <- place_filled(BuildingType.small_mastaba, map_center(), 51)
    check_equal(length(mastaba), 10, "the parts of the mastaba")
    parts.push(mastaba)

    let before <- part_states(parts)
    check(test_save_memory(SAVE) && test_load_memory(SAVE), "the save and the load")
    for (state, old, part in part_states(parts), before, parts) {
        check_equal(state, old, "the state of the part {part}")
    }
    check(test_save_memory(SAVE), "the save after the load")
    test_drop_memory_save(SAVE)
}
