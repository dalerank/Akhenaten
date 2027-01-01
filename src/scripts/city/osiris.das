module osiris

require engine_natives
require game/figures/locust

[script_call]
function osiris_major_blessing() {
    if (random_crt() % 2 == 0) {
        religion().osiris_double_farm_yield_days = 1
        religion().osiris_double_farm_yield_used = false
        show_god_text(int(God.god_osiris), "message_blessing_from_osiris")
    } else {
        change_next_flood(20 + random_crt() % 3 * 10)
        show_god_text(int(God.god_osiris), "message_blessing_inundation_from_osiris")
    }
}

[script_call]
function osiris_minor_blessing() {
    change_next_flood(5 + random_crt() % 4 * 5)
    popup_message("message_small_blessing_from_osiris")
}

[script_call]
function osiris_major_curse() {
    if (random_crt() % 2 == 0) {
        change_next_flood(-20 - random_crt() % 3 * 10)
        popup_message("message_wrath_of_osiris")
    } else {
        popup_message("message_wrath_of_osiris_2")
        start_locust_plague()
    }
}

[script_call]
function osiris_minor_curse() {
    if (random_crt() % 2 == 0) {
        religion().osiris_flood_will_destroy_active = int(OsirisCurse.pending)
        show_god_text(int(God.god_osiris), "message_osiris_is_upset")
    } else {
        change_next_flood(-5 - random_crt() % 4 * 5)
        show_god_text(int(God.god_osiris), "message_wrath_of_osiris_4")
    }
}
