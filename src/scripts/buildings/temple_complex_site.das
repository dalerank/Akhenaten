module temple_complex_site

require building_data
require strings

enum SiteUpgrade {
    altar = 1
    oracle = 2
}

struct ComplexData {
    style : uint8
    upgrades : uint8
}

let PART_SIZE = 3
let DIRECTIONS = fixed_array("n", "e", "s", "w")
let PART_STEPS = fixed_array(int2(0, -PART_SIZE), int2(PART_SIZE, 0), int2(0, PART_SIZE), int2(-PART_SIZE, 0))

let SMALL_STATUES = fixed_array('^', '>', 'v', '<')
let LONG_STATUES_FIRST = fixed_array('n', 'e', 's', 'w')
let LONG_STATUES_SECOND = fixed_array('N', 'E', 'S', 'W')

let NORTH_SITE = fixed_array(
    "3eE1wW3",
    "2eE1wW2",
    "3eE1wW3",
    "2001002",
    "00...00",
    "<0...0>",
    "<0M..0>",
    "11...11",
    "<0...0>",
    "<0O..0>",
    "11...11",
    "<0...0>",
    "<0A..0>"
)

let EAST_SITE = fixed_array(
    "^^1^^1^^02323",
    "0010010000SSS",
    ".........0sss",
    ".........1111",
    "M..O..A..0NNN",
    "0010010000nnn",
    "vv1vv1vv02323"
)

let SOUTH_SITE = fixed_array(
    "<0...0>",
    "<0...0>",
    "11M..11",
    "<0...0>",
    "<0...0>",
    "11O..11",
    "<0...0>",
    "<0...0>",
    "00A..00",
    "2001002",
    "3eE1wW3",
    "2eE1wW2",
    "3eE1wW3"
)

let WEST_SITE = fixed_array(
    "32320^^1^^1^^",
    "SSS0000100100",
    "sss0.........",
    "1111.........",
    "NNN0M..O..A..",
    "nnn0000100100",
    "32320vv1vv1vv"
)

function each_mark_in(rows : string[]; draw : block<(place : int2; mark : int) : void>) {
    for (row, y in rows, count()) {
        for (x in range(length(row))) {
            invoke(draw, int2(x, y), character_at(row, x))
        }
    }
}

function each_mark(orientation : int; draw : block<(place : int2; mark : int) : void>) {
    if (orientation == 0) {
        each_mark_in(NORTH_SITE, draw)
    } elif (orientation == 1) {
        each_mark_in(EAST_SITE, draw)
    } elif (orientation == 2) {
        each_mark_in(SOUTH_SITE, draw)
    } elif (orientation == 3) {
        each_mark_in(WEST_SITE, draw)
    }
}

function site_size(orientation : int) : int2 {
    if (orientation < 0 || orientation >= length(DIRECTIONS)) {
        return int2(0, 0)
    }
    return orientation % 2 == 0 ? int2(length(NORTH_SITE[0]), length(NORTH_SITE)) : int2(length(EAST_SITE[0]), length(EAST_SITE))
}

function side_of(marks : int[4]; mark : int) : int {
    for (side in range(4)) {
        if (marks[side] == mark) {
            return side
        }
    }
    return -1
}

function long_statue_image(params : building_static_params; side, view : int; second : bool) : int {
    let first_leads = side % 2 == 0 ? view == 3 || view == 0 : view < 2
    return params.first_image("statue_2n") + (8 + 2 * (side - view)) % 8 + (second == first_leads ? 1 : 0)
}

function ground_image(params : building_static_params; mark, view : int) : int {
    if (mark >= '0' && mark <= '3') {
        return params.first_image("tiles_0") + mark - '0'
    }
    let small = side_of(SMALL_STATUES, mark)
    if (small >= 0) {
        return params.first_image("statue_1") + (4 + small - view) % 4
    }
    let first = side_of(LONG_STATUES_FIRST, mark)
    if (first >= 0) {
        return params.long_statue_image(first, view, false)
    }
    return params.long_statue_image(side_of(LONG_STATUES_SECOND, mark), view, true)
}

function temple_image(params : building_static_params; mark, orientation : int) : int {
    let side = orientation % 2 == 0 ? "w" : "n"
    if (mark == 'M') {
        return params.first_image("main_{side}")
    }
    return params.first_image(mark == 'O' ? "oracle_{side}" : "altar_{side}")
}

function is_temple_mark(mark : int) : bool {
    return mark == 'M' || mark == 'O' || mark == 'A'
}

function view_turn() : int {
    return camera_orientation() / 2
}

function facing() : int {
    return (city_planner().global_rotation + view_turn()) % 4
}

function is_complex(b : Building) : bool {
    return b.params().flags.is_temple_complex
}

function has_upgrade(var temple : Building; upgrade : SiteUpgrade) : bool {
    return (int(temple.data(type<ComplexData>).upgrades) & int(upgrade)) != 0
}

function site_orientation(var temple : Building) : int {
    return (5 - int(temple.data(type<ComplexData>).style) / 2) % 4
}

function site_style(orientation : int) : int {
    return (10 - 2 * orientation) % 8
}

function upgrade_kind(params : building_static_params) : SiteUpgrade {
    return params.needs.oracle ? SiteUpgrade.oracle : SiteUpgrade.altar
}

function offers(var temple : Building; kind : SiteUpgrade; upgrade : BuildingType) : bool {
    let oracle = kind == SiteUpgrade.oracle
    for (i in range(temple.temple_upgrades_count(oracle))) {
        if (temple.temple_upgrade_at(oracle, i) == upgrade) {
            return true
        }
    }
    return false
}

function find_part(var temple : Building; kind : SiteUpgrade) : Building? {
    var part = temple.next_part()
    while (part != null && part.id != temple.id) {
        if (temple.offers(kind, part.building_type)) {
            return part
        }
        part = part.next_part()
    }
    return null
}

function draw_upgraded_parts(var temple : Building) {
    let altar_built = temple.has_upgrade(SiteUpgrade.altar)
    var part = unsafe(addr(temple))
    while (part != null && is_complex(*part)) {
        let turn = (1 + view_orientation(site_orientation(*part))) % 2
        let params & = unsafe(part.params())
        var image = params.first_image("part_0") + 3 * turn
        if (int(part.prev_part_building_id) != 0 && int(part.next_part_building_id) != 0) {
            image = altar_built ? params.first_image("part_upgraded") + turn : params.first_image("part_1") + 3 * turn
        }
        part.place_part(part.tile, part.size, image)
        part = part.next_part()
    }
}

function build_upgrade(var temple : Building; kind : SiteUpgrade) {
    var stored = temple.data(type<ComplexData>)
    stored.upgrades = uint8(int(stored.upgrades) | int(kind))
    temple.draw_upgraded_parts()
}

[script_call]
function upgrade_temple_complex(id : int; upgrade : BuildingType) : bool {
    var temple = building_at(id)
    if (temple == null) {
        return false
    }
    for (kind in fixed_array(SiteUpgrade.altar, SiteUpgrade.oracle)) {
        if (temple.offers(kind, upgrade)) {
            build_upgrade(*temple, kind)
            return true
        }
    }
    return false
}
