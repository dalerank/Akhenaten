require tests/industry

let JEWELER = BuildingType.jewels_workshop
let DISCOUNT = "gameplay_change_jeweler_nearby_discount"

function staff_jeweler(id : int) : Workshop {
    staff_building(id, STAFF)
    var jeweler = Workshop(id = id, materials <- [Resource.gems], product = Resource.luxury_goods)
    jeweler.fill(LOAD)
    return <- jeweler
}

[export]
function run_test() {
    set_feature(DISCOUNT, false)
    start_city()
    var alone <- staff_jeweler(place_checked(JEWELER))
    alone.check_cycle()

    start_city()
    set_feature(DISCOUNT, true)
    let center = map_center()
    var middle <- staff_jeweler(create_building(JEWELER, center))
    create_building(JEWELER, center - int2(2, 0))
    create_building(JEWELER, center + int2(2, 0))
    make_days(middle.id, 40)
    middle.check_state(DONE, LOAD, "beside two jewelers")
    test_building_spawn_figure(middle.id)
    middle.check_state(0, LOAD - 90, "after the cart, beside two jewelers")
}
