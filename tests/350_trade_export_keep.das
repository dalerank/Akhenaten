require tests/integral_test

// OG trade_export_keep (empire.c empire_update_export_keep): what the city keeps before it exports a surplus,
// per category.

// Scenario ids of monuments.
let SMALL_PYRAMID = 13
let GRAND_PYRAMID = 17
let SMALL_MASTABA = 18
let SMALL_OBELISK = 22
let GOLD_REQUEST = 46001

// trade_recommends.txt: under 1000 people, under 2500, under 5000, more.
struct Keep {
    people : int
    food : int
    goods : int
    papyrus : int
    luxury : int
}

let KEEP_BY_PEOPLE = fixed_array(
    Keep(people = 500, food = 600, goods = 400, papyrus = 300, luxury = 200),
    Keep(people = 1000, food = 1200, goods = 800, papyrus = 600, luxury = 400),
    Keep(people = 3000, food = 2400, goods = 1600, papyrus = 1200, luxury = 800),
    Keep(people = 6000, food = 4000, goods = 3000, papyrus = 2000, luxury = 1500))

struct GoodRequest {
    tag_id : int
    resource : int
    amount : int
    months_initial : int
}

function check_keep(resource : Resource; want : int; what : string) {
    test_trade_update_export_keep()
    check_equal(test_trade_export_keep(resource), want, "{resource}, {what}")
}

[export]
function run_test() {
    test_reload_city_session()
    for (keep in KEEP_BY_PEOPLE) {
        test_set_city_population(keep.people)
        let what = "{keep.people} people"
        check_keep(Resource.grain, keep.food, what)
        check_keep(Resource.fish, keep.food, what)
        check_keep(Resource.pottery, keep.goods, what)
        check_keep(Resource.beer, keep.goods, what)
        check_keep(Resource.linen, keep.goods, what)
        check_keep(Resource.papyrus, keep.papyrus, what)
        check_keep(Resource.luxury_goods, keep.luxury, what)
    }

    // (workshops that use it + 1) * 200; the default map has no staffed workshops.
    for (raw in fixed_array(Resource.reeds, Resource.clay, Resource.gems, Resource.barley, Resource.flax,
        Resource.straw, Resource.copper, Resource.timber, Resource.henna)) {
        check_keep(raw, 200, "no workshops")
    }

    set_monument_slots(int3(0))
    check_keep(Resource.stone, 500, "no monument")
    check_keep(Resource.bricks, 500, "no monument")
    check_keep(Resource.granite, 500, "no monument")
    set_monument_slots(int3(SMALL_PYRAMID, 0, 0))
    check_keep(Resource.stone, 4800 + 500, "an unplaced small pyramid")
    check_keep(Resource.limestone, 19200 + 500, "an unplaced small pyramid")
    check_keep(Resource.bricks, 500, "an unplaced small pyramid")
    set_monument_slots(int3(SMALL_MASTABA, SMALL_MASTABA, SMALL_OBELISK))
    check_keep(Resource.bricks, 2 * 10800 + 500, "two unplaced small mastabas")
    check_keep(Resource.granite, 10500, "an unplaced small obelisk")
    set_monument_slots(int3(GRAND_PYRAMID, 0, 0))
    check_keep(Resource.stone, 30000, "the cap with a grand pyramid")
    set_monument_slots(int3(0))

    for (other in fixed_array(Resource.weapons, Resource.gold, Resource.oil, Resource.marble, Resource.lamps,
        Resource.paint)) {
        check_keep(other, 1000, "other goods")
    }

    call_record_native("city_create_good_request", GoodRequest(tag_id = GOLD_REQUEST, resource = int(Resource.gold),
        amount = 5, months_initial = 9))
    city_request_execute(GOLD_REQUEST)
    test_process_events()
    check(test_request_is_active(GOLD_REQUEST) != 0, "the request for gold waits")
    check_keep(Resource.gold, 1500, "a request for 5 loads")

    test_burial_provisions_clear()
    test_burial_provisions_set(Resource.oil, 3)
    check_keep(Resource.oil, 1300, "burial provisions of 3 loads")
    test_burial_provisions_clear()
}
