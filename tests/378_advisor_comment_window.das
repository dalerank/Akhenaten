require tests/integral_test

// OG windows 0x4F/0x50: a click on a chief advisor row opens the comment panel with its text and the
// advisor it points to; a click on a god in the religion advisor opens the god's description (group 59, 32+god).

let CHIEF = "advisor_chief_window"
let COMMENT = "advisor_comment_window"
let COMMENT_TEXTS = 61
let HEALTH_COMMENT = 119
let GOD_TEXTS = 59
let GOD_DESCRIPTION = 32

// Clicks the report rows from the top and counts the comments they open; stops with the wanted comment open.
function open_comments(wanted : string = "") : int {
    show_advisor(Advisor.chief)
    var comments = 0
    for (row in range(test_window_list_size(CHIEF, "chief_report_list"))) {
        send_window_event(CHIEF, "row_click", row)
        if (ui_window_is(COMMENT)) {
            comments++
            if (wanted != "" && test_window_ui_text(COMMENT, "text") == wanted) {
                break
            }
            window_go_back()
            test_pump_frames(2)
        }
    }
    return comments
}

[export]
function run_test() {
    test_ensure_city_session()
    test_advisor_state_clear()
    test_advisor_state_set("health", 55)
    open_comments(loc(COMMENT_TEXTS, HEALTH_COMMENT))
    check(ui_window_is(COMMENT), "a row opens the health comment")
    send_window_event(COMMENT, "go_advisor")
    check_equal(game_window_get_id(), "advisor_health_window", "the window the health comment points to")

    test_advisor_state_set("sentiment", 40)
    let unhappy = open_comments()
    test_advisor_state_set("sentiment", 100)
    check_equal(open_comments(), unhappy - 2, "the two rows of a sentiment of 100 open no comment")

    show_advisor(Advisor.religion)
    send_window_event("advisor_religion_window", "god_click", int(God.god_ra))
    check(ui_window_is("god_description_window"), "a click on Ra opens the description")
    check_equal(test_window_ui_text("god_description_window", "text"), loc(GOD_TEXTS, GOD_DESCRIPTION + int(God.god_ra)),
        "the description of Ra")

    ui_window_city_show()
    test_advisor_state_clear()
    test_pump_frames(2)
}
