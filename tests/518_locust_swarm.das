require tests/events

let LOCUST = FigureType.locust
let GOING_TO_FIELD = 121
let WAITS_FOR_FLOOD = -1
let CHAIN = 9420

function check_waits(what : string) {
    check_equal(test_plagues_locusts_countdown(), WAITS_FOR_FLOOD, "the plague after {what}")
    check_equal(test_count_figures(LOCUST), 0, "locusts after {what}")
    test_plagues_set_locusts_countdown(0)
}

[export]
function run_test() {
    test_reload_city_session()
    test_set_treasury(50000)
    let locust = create_figure(LOCUST)
    check_equal(figure_get_type(locust), int(LOCUST), "the type of a locust")
    test_figure_set_action(locust, GOING_TO_FIELD)
    test_figure_update_animation(locust)
    check_equal(figure_get_anim_key(locust), "walk", "the animation of a locust on its way")
    city_remove_figures(int(LOCUST))

    test_plagues_set_locusts_countdown(0)
    for (_ in range(40)) {
        if (test_plagues_locusts_countdown() != WAITS_FOR_FLOOD) {
            test_run_console_command("god_major_curse {int(God.god_osiris)}")
        }
    }
    check_waits("the curse of Osiris")
    fire_event(ChainEvent(kind = EventType.locusts, amount = 3))
    check_waits("the event")
    test_run_console_command("locust_start_plague")
    check_waits("the command")

    create_chain_event(ChainEvent(tag_id = CHAIN, kind = EventType.locusts, amount = 2))
    city_event_fire_chain(CHAIN)
    test_process_scenario_events()
    check_waits("the event of a chain")
}
