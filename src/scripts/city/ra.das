module ra

require engine_natives

struct RaRules {
    trade_months : int = 12
    major_kingdom_change : int = 15
    minor_kingdom_change : int = 5
}

let ra_rules = RaRules()

[script_call]
function ra_major_blessing() {
    if (random_crt() % 2 == 0) {
        religion().ra_150_export_profits_months_left = ra_rules.trade_months
        show_god_text(int(God.god_ra), "message_blessing_trade_from_ra")
    } else {
        kingdom().change_rating(ra_rules.major_kingdom_change)
        show_god_text(int(God.god_ra), "message_blessing_reputation_from_ra")
    }
}

[script_call]
function ra_minor_blessing() {
    if (random_crt() % 2 == 0) {
        religion().ra_slightly_increased_trading_months_left = ra_rules.trade_months
        popup_message("message_minor_blessing_trading_from_ra")
    } else {
        kingdom().change_rating(ra_rules.minor_kingdom_change)
        popup_message("message_minor_blessing_from_ra")
    }
}

[script_call]
function ra_major_curse() {
    if (random_crt() % 3 == 0) {
        religion().ra_harshly_reduced_trading_months_left = ra_rules.trade_months
        popup_message("message_wrath_of_ra_2")
    } elif (random_crt() % 3 == 1) {
        kingdom().change_rating(-ra_rules.major_kingdom_change)
        popup_message("message_wrath_of_ra")
    } else {
        religion().ra_no_traders_months_left = ra_rules.trade_months
        popup_message("message_wrath_of_ra_3")
    }
}

[script_call]
function ra_minor_curse() {
    if (random_crt() % 2 == 0) {
        religion().ra_slightly_reduced_trading_months_left = ra_rules.trade_months
        show_god_text(int(God.god_ra), "message_ra_is_upset")
    } else {
        kingdom().change_rating(-ra_rules.minor_kingdom_change)
        show_god_text(int(God.god_ra), "message_ra_is_upset_2")
    }
}
