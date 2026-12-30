require tests/integral_test

let EMPLOYEES = 11
let NO_CATEGORY = -1
let EMPLOYEES_NEEDED = "message_employees_needed"
let FIRE = "message_fire_in_the_village"

function check_category(key : string; want : int) {
    check_equal(popup_message_category_for_key(key), want, "the category of {key}")
}

function check_known(key : string) {
    check_not_equal(lang_get_message_uid(key), 0, "the id of {key}")
}

function close_dialogs() {
    for (_ in range(4)) {
        window_go_back()
    }
}

function post(key : string) : int {
    let before = city_message_count()
    ui_popup_message(key)
    test_process_events()
    test_process_events()
    check_equal(city_message_count(), before + 1, "the messages after {key}")
    let message = city_message_count() - 1
    check_equal(lang_get_message_id(city_message_mm_text_id(message)), key, "the last message")
    return message
}

[export]
function run_test() {
    test_ensure_city_session()
    check_category(EMPLOYEES_NEEDED, EMPLOYEES)
    check_category("message_price_increased", 6)
    check_category("message_kingdome_raises_wages", 8)
    check_category("message_increased_trading", 7)
    check_category("message_storage_yards_ready_to_fulfill_request", 2)
    check_category(FIRE, NO_CATEGORY)
    check_category("message_template_general", NO_CATEGORY)
    check_known("message_template_general")
    check_known("message_kingdome_raises_wages")
    check_known("message_price_increased")
    check_known("message_trade_stopped")

    popup_messages_set_banner(EMPLOYEES, true)
    check(popup_messages_want_banner(EMPLOYEES), "the messages of employees show a banner")
    let banner = post(EMPLOYEES_NEEDED)
    check(!city_message_is_read(banner), "the message of the banner is not read")
    let clicked = city_message_find_index_by_sequence(city_message_sequence(banner))
    check_equal(clicked, banner, "the message that the banner opens")
    city_message_show_from_archive(clicked)
    check(city_message_is_read(clicked), "the message is read after a click on the banner")
    close_dialogs()

    popup_messages_set_banner(EMPLOYEES, false)
    check(city_message_is_read(post(EMPLOYEES_NEEDED)), "a message without a banner is read")
    close_dialogs()

    game_feature_set("gameopt_popup_messages", 65535)
    check(city_message_is_read(post(FIRE)), "a message without a category is read")
    close_dialogs()
}
