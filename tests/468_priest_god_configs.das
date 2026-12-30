require tests/services

struct Priest {
    god : string
    temple : BuildingType
    overlay : Overlay
}

let PRIESTS = fixed_array(
    Priest(god = "osiris", temple = BuildingType.temple_osiris, overlay = Overlay.religion_osiris),
    Priest(god = "ra", temple = BuildingType.temple_ra, overlay = Overlay.religion_ra),
    Priest(god = "ptah", temple = BuildingType.temple_ptah, overlay = Overlay.religion_ptah),
    Priest(god = "seth", temple = BuildingType.temple_seth, overlay = Overlay.religion_seth),
    Priest(god = "bast", temple = BuildingType.temple_bast, overlay = Overlay.religion_bast))

function priest_of(temple : int) : int {
    return test_building_figure_id(temple, int(BuildingSlot.service))
}

function send_priest(priest : Priest) : int {
    let service = Service(kind = priest.temple, walker = FigureType.priest, staff = 8)
    let temple = place_service(service)
    for (_ in range(10)) {
        if (priest_of(temple) == 0) {
            test_building_call(temple, "spawn_figure")
        }
    }
    return temple
}

function check_priest(priest : Priest; temple : int; what : string) {
    let id = priest_of(temple)
    check_equal(figure_get_type(id), int(FigureType.priest), "the priest of {priest.god} {what}")
    check_equal(figure_get_home_building_id(id), temple, "the temple of the priest of {priest.god} {what}")
    check_equal(test_figure_sound(id, "god_love_festival"), "priest_{priest.god}_e01.wav", "his sound {what}")
    check_equal(figure_at(id).overlay, priest.overlay, "the overlay of the priest of {priest.god} {what}")
    let phrase = string(test_figure_phrase(id))
    check(find(phrase, ":priest_{priest.god}_") >= 0, "the phrase of the priest of {priest.god} {what}: {phrase}")
    check_equal(figure_get_anim_key(id), "walk", "the animation of the priest of {priest.god} {what}")
}

function check_houses(priest : Priest; temple : int) {
    let id = priest_of(temple)
    var hut = 0
    for (i in range(9)) {
        let tile = figure_get_tile(id) + int2(i % 3 - 1, i / 3 - 1)
        if (hut == 0 && i != 4) {
            hut = test_building_create(BuildingType.house_crude_hut, tile.x, tile.y)
        }
    }
    check(hut != 0 && test_house_set_population(hut, 10) > 0, "a house near the priest of {priest.god}")
    test_figure_provide_service(id)
    for (other in PRIESTS) {
        check_equal(coverage_of(hut, "temple_{other.god}"), other.god == priest.god ? COVERED : 0,
            "{other.god} in a house of the priest of {priest.god}")
    }
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(100000)
    let temples <- [for (priest in PRIESTS); send_priest(priest)]
    test_run_ticks(5)
    for (priest, temple in PRIESTS, temples) {
        check_priest(priest, temple, "")
    }
    check_equal(test_save_roundtrip("test_priests.svx"), "", "what changes in a save")
    test_run_ticks(5)
    for (priest, temple in PRIESTS, temples) {
        check_priest(priest, temple, "after loading")
        check_houses(priest, temple)
    }
}
