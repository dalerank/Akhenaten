require tests/industry

let WORKSHOP = BuildingType.chariots_workshop
let NEEDS_WEAPONS = "gameplay_chariots_workshop_needs_weapons"
let CHANNEL = "chariots_workshop"

function place_workshop() : int {
    let id = place_checked(WORKSHOP)
    test_building_set_workers(id, 20)
    return id
}

function channel_views() : int {
    return test_sound_city_channel_views(test_sound_city_channel(CHANNEL))
}

function check_city_sound(id : int) {
    let before = channel_views()
    check_equal(test_sound_city_mark_building(id, 4), test_sound_city_channel(CHANNEL), "the ambient channel")
    let marked = channel_views()
    check_equal(marked, before + 4, "views of the channel")
    test_sound_city_decay_views()
    check_equal(channel_views(), marked / 2, "views of the channel after they fade")
}

[export]
function run_test() {
    set_feature(NEEDS_WEAPONS, false)
    start_city()
    let first = place_workshop()
    check_equal(building_at(first).size, 4, "the size")
    check_equal(building_at(first).second_input, Resource.none, "the second material")
    check_equal(building_static_labor_category(WORKSHOP), int(LaborCategory.military), "the labor category")
    check_city_sound(first)

    check(!animates(first), "no chariots without timber")
    add_goods(first, Resource.timber, LOAD)
    check(animates(first), "chariots from timber alone")
    building_at(first).consume_resource(Resource.timber, LOAD)
    check_day_stops_animation(first)

    set_feature(NEEDS_WEAPONS, true)
    let second = place_workshop()
    check_equal(building_at(second).second_input, Resource.weapons, "the second material of a new workshop")
    animates(first)
    check_equal(building_at(first).second_input, Resource.weapons, "the second material of the old workshop")
    add_goods(second, Resource.timber, LOAD)
    check(!animates(second), "no chariots from timber alone with the feature")
    add_goods(second, Resource.weapons, LOAD)
    check(animates(second), "chariots from timber and weapons")
}
