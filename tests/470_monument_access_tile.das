require tests/monuments

let SITE = int2(60)

function place(kind : BuildingType; complex : bool) : int {
    start_monument_city()
    if (complex) {
        Causeway(complex = SITE).prepare()
    }
    let id = test_building_place(kind, SITE)
    if (!check_building_placed(id, kind)) {
        panic("no monument to test")
    }
    return id
}

function check_gate(kind : BuildingType; shift, outer, kinds : int; complex : bool = false) {
    var seen : table<BuildingType>
    for (part in monument_parts(place(kind, complex))) {
        let part_kind = building_at(part).building_type
        seen.insert(part_kind)
        check_equal(test_building_access_tile(part), SITE + int2(0, part_kind == kind ? shift : outer),
            "the access tile of the {part_kind} of {kind}")
    }
    check_equal(length(seen), kinds, "the kinds of parts of {kind}")
}

function check_access_point(kind : BuildingType; parts : int) {
    let id = place(kind, false)
    check_equal(length(monument_parts(id)), parts, "the parts of {kind}")
    for (part in monument_parts(id)) {
        check_equal(test_building_access_tile(part), test_monument_access_point(part), "the access tile of {kind}")
    }
}

[export]
function run_test() {
    check_gate(BuildingType.small_mastaba, 10, 10, 4)
    check_gate(BuildingType.medium_mastaba, 14, 14, 4)
    check_gate(BuildingType.large_mastaba, 18, 18, 4)
    check_gate(BuildingType.small_stepped_pyramid, 10, 10, 3)
    check_gate(BuildingType.medium_stepped_pyramid, 14, 14, 3)
    check_gate(BuildingType.large_stepped_pyramid, 22, 22, 3)
    check_gate(BuildingType.stepped_pyramid_complex, 22, 22, 4, true)
    check_gate(BuildingType.grand_stepped_pyramid_complex, 22, 22, 3, true)
    check_gate(BuildingType.small_bent_pyramid, 10, 10, 3)
    check_gate(BuildingType.medium_bent_pyramid, 14, 14, 3)
    check_gate(BuildingType.small_pyramid, 10, 10, 3)
    check_gate(BuildingType.medium_pyramid, 14, 14, 3)
    check_gate(BuildingType.large_pyramid, 22, 22, 3)
    check_gate(BuildingType.pyramid_complex, 22, 22, 3, true)
    check_gate(BuildingType.grand_pyramid_complex, 22, 22, 3, true)
    check_gate(BuildingType.small_mudbrick_pyramid, 10, 10, 3)
    check_gate(BuildingType.medium_mudbrick_pyramid, 14, 14, 3)
    check_gate(BuildingType.large_mudbrick_pyramid, 18, 18, 3)
    check_gate(BuildingType.mudbrick_pyramid_complex, 22, 18, 3, true)
    check_gate(BuildingType.grand_mudbrick_pyramid_complex, 22, 18, 3, true)
    check_access_point(BuildingType.sphinx, 3)
    check_access_point(BuildingType.caesareum, 9)
}
