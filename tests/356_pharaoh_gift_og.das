require tests/requests

// OG scenario_events.c:473-581, gift_buttons.c: a gift from Pharaoh that fits is accepted or refused, one that fits by half
// can be put off, one that does not fit is offered again a month later, once more a month after that, and then it is lost.
// Money goes to the treasury. Each answer fires its next event. Without Pharaoh data no message is posted, so the offer is
// checked in the log.

let TREASURY = 1000

enum GiftState {
    offered = 1
    offer_again = 2
    offered_again = 3
    offer_last = 4
    offered_last = 5
    too_late = 8
    done = 9
}

let REFUSE = 1
let LATER = 2
let ACCEPT = 4

let NO_ROOM = fixed_array(GiftState.offer_again, GiftState.offer_last, GiftState.too_late, GiftState.done, GiftState.done)

function offer_gift(gift : CityRequest; rating : Outcomes) : int {
    let tag = gift.tag_id
    test_kingdom_set_rating(50)
    call_record_native("city_create_pharaoh_gift", gift)
    create_outcomes(tag, rating)
    city_request_execute(tag)
    return test_event_id_by_tag(tag)
}

function check_gift(id : int; state : GiftState; what : string) {
    check_equal(test_event_state(id), int(state), "the state of the gift {what}")
}

function check_offer(id, buttons : int) {
    check_gift(id, GiftState.offered, "that is offered")
    check_log("[gift] offer event={id} buttons={buttons} ")
}

function answer_gift(id, button, rating : int) {
    test_gift_reply(id, button)
    test_process_scenario_events()
    check_gift(id, GiftState.done, "after the answer {button}")
    check_equal(test_kingdom_rating(), rating, "the kingdom rating after the answer {button}")
}

function check_money() {
    test_set_treasury(TREASURY)
    let gift = offer_gift(CityRequest(tag_id = 47201, amount = 300), Outcomes(completed = 4))
    check_offer(gift, ACCEPT | REFUSE)
    answer_gift(gift, ACCEPT, 54)
    check_equal(test_treasury(), TREASURY + 300, "the treasury after the gift")
    check_log("[gift] accepted event={gift} delivered=300")
}

function check_refused() {
    test_set_treasury(TREASURY)
    let gift = offer_gift(CityRequest(tag_id = 47211, amount = 200), Outcomes(refused = -3))
    answer_gift(gift, REFUSE, 47)
    check_equal(test_treasury(), TREASURY, "the treasury after a refused gift")
    check_log("[gift] refused event={gift}")
    check_equal(test_gift_reply(gift, ACCEPT), 0, "a second answer")
    check_equal(test_treasury(), TREASURY, "the treasury after the second answer")
}

function check_later() {
    allow_building(BuildingType.storage_yard)
    let yard = create_building(BuildingType.storage_yard)
    test_building_force_road_access(yard)
    test_building_set_workers(yard, 6)
    test_storage_yard_set_state(yard, Resource.pottery, int(StorageState.accept))
    let pottery = CityRequest(tag_id = 47221, resource = Resource.pottery, amount = 40)
    let gift = offer_gift(pottery, Outcomes(completed = 2))
    check_offer(gift, ACCEPT | LATER | REFUSE)

    test_gift_reply(gift, LATER)
    check_gift(gift, GiftState.offer_again, "that is put off")
    test_process_scenario_events()
    check_gift(gift, GiftState.offered_again, "a month later")
    test_gift_reply(gift, LATER)
    test_process_scenario_events()
    check_gift(gift, GiftState.offered_last, "that is put off twice")
    answer_gift(gift, ACCEPT, 52)
    let accepted = "[gift] accepted event={gift} delivered="
    check_log(accepted)
    check_no_log("{accepted}0")
    check_no_log("{accepted}40")
}

function check_no_room() {
    test_reload_city_session()
    let granite = CityRequest(tag_id = 47231, resource = Resource.granite, amount = 20)
    let gift = offer_gift(granite, Outcomes(too_late = -5))
    for (state, month in NO_ROOM, count()) {
        if (month > 0) {
            test_process_scenario_events()
        }
        check_gift(gift, state, "without room, month {month}")
    }
    check_equal(test_kingdom_rating(), 45, "the kingdom rating after a lost gift")
}

[export]
function run_test() {
    test_reload_city_session()
    check_money()
    check_refused()
    check_later()
    check_no_room()
}
