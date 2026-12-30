require tests/plague

let ALTAR_UPGRADE = 1

function step_on(walker : int; tile : int2) {
    test_figure_combat_attack_at(walker, tile.x, tile.y)
}

function create_priest(temple : int; tile : int2) : int {
    let priest = create_figure(FigureType.priest, tile)
    test_figure_set_home(priest, temple)
    return priest
}

function place_temple(kind : BuildingType) : int {
    let temple = test_building_place(kind)
    check_building_placed(temple, kind)
    return temple
}

function check_cured(healer, carrier : int; what : string) {
    check(is_gone(carrier), "the carrier is gone, {what}")
    check(is_alive(healer), "the healer lives on, {what}")
}

function check_herbalist(road : int2) {
    let carrier = create_figure(CARRIER, road)
    let herbalist = create_figure(FigureType.herbalist, road)
    step_on(herbalist, road)
    check_cured(herbalist, carrier, "a herbalist comes")

    let tile = road + int2(1, 0)
    let second = create_figure(FigureType.herbalist, tile)
    let guest = create_figure(CARRIER, tile)
    step_on(guest, tile)
    check_cured(second, guest, "the carrier comes to a herbalist")

    let third = create_figure(FigureType.herbalist, road + int2(2, 0))
    let neighbour = create_figure(CARRIER, road + int2(3, 0))
    test_figure_provide_service(third)
    check(is_alive(neighbour), "a herbalist on the next tile")
    test_figure_kill(neighbour)
    check(is_corpse(neighbour), "the carrier is dead")
    step_on(third, road + int2(3, 0))
    check(is_gone(neighbour), "the corpse of a carrier")
}

function check_priests(tile : int2) {
    let bast = place_temple(BuildingType.temple_bast)
    let ra = place_temple(BuildingType.temple_ra)
    let carrier = create_figure(CARRIER, tile)
    let priest = create_priest(bast, tile)
    step_on(priest, tile)
    check(is_alive(carrier), "a priest of Bast without a complex")
    let complex = place_temple(BuildingType.temple_complex_bast)
    step_on(priest, tile)
    check(is_alive(carrier), "a priest of Bast without the altar")
    set_building_property(complex, "temple_complex_upgrades", ALTAR_UPGRADE)
    step_on(priest, tile)
    check_cured(priest, carrier, "a priest of Bast comes")

    let next = tile + int2(1, 0)
    let host = create_priest(bast, next)
    let guest = create_figure(CARRIER, next)
    step_on(guest, next)
    check_cured(host, guest, "the carrier comes to a priest of Bast")

    let last = tile + int2(2, 0)
    let stranger = create_priest(ra, last)
    let sick = create_figure(CARRIER, last)
    step_on(stranger, last)
    step_on(sick, last)
    check(is_alive(sick), "a priest of Ra")
}

[export]
function run_test() {
    set_feature("gameplay_change_apothecary_remake", false)
    set_feature("gameplay_change_remake_disease", false)
    start_plague_city()
    let road = map_center()
    place_road(road, road + int2(8, 0))
    check_herbalist(road)
    check_priests(road + int2(5, 0))
}
