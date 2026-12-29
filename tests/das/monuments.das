module monuments shared public

require tests/integral_test public

let BLOCK_PHASE = 2

function monument_parts(id : int) : array<int> {
    var parts : array<int>
    var part = building_at(id).main_part()
    for (_ in range(400)) {
        if (part != null) {
            parts.push(int(part.id))
            part = part.next_part()
        }
    }
    return <- parts
}

function place_in_block_phase(kind : BuildingType; tile : int2) : int {
    let monument = test_building_place(kind, tile)
    if (check(monument != 0, "{kind} is placed")) {
        test_monument_set_phase(monument, BLOCK_PHASE)
        pyramid_start_block_phase(monument)
        check_equal(test_monument_phase(monument), BLOCK_PHASE, "the phase of {kind}")
    }
    return monument
}
