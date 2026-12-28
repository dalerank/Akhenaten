module event_auto_phrases

require engine_natives

[on_load]
function load_event_follow_ups() {
    add_event_follow_up(0, "Eg. City under attack", EventType.request, EventSubtype.city_asks_for_troops,
        PhraseMessage.egyptian_city_attacked_no_reason_p_a)
    add_event_follow_up(1, "Distant Battle", EventType.request, EventSubtype.distant_battle,
        PhraseMessage.distant_battle_no_reason_p_a)
    add_event_follow_up(2, "General request", EventType.request, EventSubtype.generic_request,
        PhraseMessage.general_request_no_reason_p_a)
    add_event_follow_up(3, "Great festival", EventType.request, EventSubtype.festival,
        PhraseMessage.great_festival_no_reason_p_a)
    add_event_follow_up(4, "Construction project", EventType.request, EventSubtype.construction_project,
        PhraseMessage.project_no_reason_p_a)
    add_event_follow_up(5, "Famine relief", EventType.request, EventSubtype.famine, PhraseMessage.famine_no_reason_p_a)
    add_event_follow_up(6, "Threat", EventType.request, EventSubtype.city_generic_trouble,
        PhraseMessage.threat_no_reason_p_a)
    add_event_follow_up(7, "Eg. City falls", EventType.city_status_change, EventSubtype.city_fell_to_enemy,
        PhraseMessage.eg_city_falls_no_reason_a)
    add_event_follow_up(8, "Foreign city conquered", EventType.city_status_change, EventSubtype.foreign_city_conquered,
        PhraseMessage.foreign_city_conquered_no_reason_a)
    add_event_follow_up(9, "Trade route becomes available", EventType.city_status_change, EventSubtype.new_trade_route,
        PhraseMessage.route_opened_no_reason_a)
    add_event_follow_up(10, "Trade route shuts down", EventType.city_status_change, EventSubtype.lost_trade_route,
        PhraseMessage.route_closed_no_reason_a)
    add_event_follow_up(11, "Trade city under siege", EventType.city_status_change, EventSubtype.city_under_siege,
        PhraseMessage.trade_city_siege_no_reason_a)
    add_event_follow_up(12, "Egyptian city saved", EventType.message, EventSubtype.msg_city_saved,
        PhraseMessage.eg_city_saved_no_reason_a)
    add_event_follow_up(13, "Distant Battle won", EventType.message, EventSubtype.msg_battle_won,
        PhraseMessage.battle_won_no_reason_a)
    add_event_follow_up(14, "Distant Battle lost", EventType.message, EventSubtype.msg_distant_battle_lost,
        PhraseMessage.battle_lost_no_reason_a)
    add_event_follow_up(15, "Acknowledgement", EventType.message, EventSubtype.msg_acknowledgement,
        PhraseMessage.acknowledgement_no_reason_a)
    add_event_follow_up(16, "Foreign army attacks", EventType.invasion, EventInvader.enemy,
        PhraseMessage.foreign_army_attacks_you_no_reason_a)
    add_event_follow_up(17, "Egyptian army attacks", EventType.invasion, EventInvader.egypt,
        PhraseMessage.eg_city_attacks_you_no_reason_a)
    add_event_follow_up(18, "Pharaoh attacks", EventType.invasion, EventInvader.pharaoh,
        PhraseMessage.pharaoh_attacks_you_no_reason_a)
    add_event_follow_up(19, "Kingdom rating increases", EventType.reputation_increase,
        PhraseMessage.rating_change_no_reason_i_a)
    add_event_follow_up(20, "Kingdom rating decreases", EventType.reputation_decrease,
        PhraseMessage.rating_change_no_reason_d_a)
    add_event_follow_up(21, "Demand increase", EventType.demand_increase, PhraseMessage.demand_change_no_reason_i_a)
    add_event_follow_up(22, "Demand decrease", EventType.demand_decrease, PhraseMessage.demand_change_no_reason_d_a)
    add_event_follow_up(23, "Price increase", EventType.price_increase, PhraseMessage.price_change_no_reason_i_a)
    add_event_follow_up(24, "Price decrease", EventType.price_decrease, PhraseMessage.price_change_no_reason_d_a)
    add_event_follow_up(25, "Wage increase", EventType.wage_increase, PhraseMessage.wage_change_no_reason_i_a)
    add_event_follow_up(26, "Wage decrease", EventType.wage_decrease, PhraseMessage.wage_change_no_reason_d_a)
    add_event_follow_up(27, "Earthquake", EventType.earthquake, PhraseMessage.earthquake_no_reason_a)
    add_event_follow_up(28, "Stormy seas", EventType.sea_trade_problem, PhraseMessage.stormy_seas_no_reason_a)
    add_event_follow_up(29, "Sandstorm", EventType.land_trade_problem, PhraseMessage.sandstorm_no_reason_a)
    add_event_follow_up(30, "Contaminated water", EventType.contaminated_water, PhraseMessage.bad_water_no_reason_a)
    add_event_follow_up(31, "Gold mine collapses", EventType.gold_mine_collapse,
        PhraseMessage.goldmine_cavein_no_reason_a)
    add_event_follow_up(32, "Flood fails", EventType.failed_flood, PhraseMessage.flood_fails_no_reason_a)
    add_event_follow_up(33, "Flood perfect", EventType.perfect_flood, PhraseMessage.perfect_flood_no_reason_a)
    add_event_follow_up(34, "Bedouin attack", EventType.invasion, EventInvader.beduins,
        PhraseMessage.bedouin_attacks_you_no_reason_a)
    add_event_follow_up(35, "Gift", EventType.gift_from_pharaoh, PhraseMessage.gift_no_reason_p_a)
}

[on_load]
function load_event_reasons() {
    add_event_reasons("Eg. City under attack - comply", EventType.request, EventSubtype.city_asks_for_troops,
        EventAction.completed, PhraseMessage.egyptian_city_attacked_comply_reason_p_a,
        [4, 1, 1, 1, 1, 1, 3, 1, 1, 0, 1, 1, 0, 1, 1, 3, 2, 2, 1, 0, 2, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Eg. City under attack - lose", EventType.request, EventSubtype.city_asks_for_troops,
        EventAction.defeat, PhraseMessage.egyptian_city_attacked_lost_battle_reason_p_a,
        [0, 1, 1, 1, 1, 1, 3, 0, 1, 1, 0, 1, 2, 1, 1, 3, 0, 0, 1, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Eg. City under attack - too late", EventType.request, EventSubtype.city_asks_for_troops,
        EventAction.toolate, PhraseMessage.egyptian_city_attacked_too_late_reason_p_a,
        [0, 1, 1, 1, 1, 2, 1, 0, 1, 1, 0, 0, 2, 1, 1, 3, 0, 0, 1, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Eg. City under attack - refuse", EventType.request, EventSubtype.city_asks_for_troops,
        EventAction.refused, PhraseMessage.egyptian_city_attacked_refuse_reason_p_a,
        [0, 1, 1, 1, 1, 2, 1, 0, 1, 1, 0, 0, 2, 1, 1, 3, 0, 0, 1, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Distant Battle - comply", EventType.request, EventSubtype.distant_battle, EventAction.completed,
        PhraseMessage.distant_battle_comply_reason_p_a,
        [1, 4, 1, 1, 1, 1, 3, 1, 0, 0, 1, 1, 1, 0, 3, 3, 2, 2, 0, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Distant Battle - lose", EventType.request, EventSubtype.distant_battle, EventAction.defeat,
        PhraseMessage.distant_battle_lost_battle_reason_p_a,
        [1, 0, 1, 1, 1, 1, 3, 0, 2, 1, 1, 1, 1, 2, 0, 3, 0, 0, 1, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Distant Battle - too late", EventType.request, EventSubtype.distant_battle, EventAction.toolate,
        PhraseMessage.distant_battle_too_late_reason_p_a,
        [1, 0, 1, 1, 1, 1, 3, 0, 2, 1, 1, 1, 1, 2, 0, 3, 0, 0, 1, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Distant Battle - refuse", EventType.request, EventSubtype.distant_battle, EventAction.refused,
        PhraseMessage.distant_battle_refuse_reason_p_a,
        [1, 0, 1, 1, 1, 1, 3, 0, 2, 1, 1, 1, 1, 2, 0, 3, 0, 0, 1, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("General request - comply", EventType.request, EventSubtype.generic_request,
        EventAction.completed, PhraseMessage.general_request_comply_reason_p_a,
        [1, 1, 4, 4, 4, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 2, 2, 1, 0, 2, 0, 2, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("General request - too late", EventType.request, EventSubtype.generic_request,
        EventAction.toolate, PhraseMessage.general_request_too_late_reason_p_a,
        [3, 3, 4, 4, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("General request - fail", EventType.request, EventSubtype.generic_request, EventAction.refused,
        PhraseMessage.general_request_refuse_reason_p_a,
        [3, 3, 4, 4, 4, 1, 0, 0, 1, 1, 0, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Great festival - comply", EventType.request, EventSubtype.festival, EventAction.completed,
        PhraseMessage.great_festival_comply_reason_p_a,
        [3, 3, 4, 4, 4, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 2, 2, 1, 0, 2, 0, 2, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Great festival - too late", EventType.request, EventSubtype.festival, EventAction.toolate,
        PhraseMessage.great_festival_too_late_reason_p_a,
        [3, 3, 4, 4, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Great festival - fail", EventType.request, EventSubtype.festival, EventAction.refused,
        PhraseMessage.great_festival_refuse_reason_p_a,
        [3, 3, 4, 4, 4, 1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Construction project - comply", EventType.request, EventSubtype.construction_project,
        EventAction.completed, PhraseMessage.project_comply_reason_p_a,
        [3, 3, 4, 4, 4, 1, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0, 2, 2, 1, 0, 2, 0, 2, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Construction project - too late", EventType.request, EventSubtype.construction_project,
        EventAction.toolate, PhraseMessage.project_too_late_reason_p_a,
        [3, 3, 4, 4, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Construction project - fail", EventType.request, EventSubtype.construction_project,
        EventAction.refused, PhraseMessage.project_refuse_reason_p_a,
        [3, 3, 4, 4, 4, 1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Famine relief - comply", EventType.request, EventSubtype.famine, EventAction.completed,
        PhraseMessage.famine_comply_reason_p_a,
        [3, 3, 4, 4, 4, 4, 1, 2, 1, 0, 1, 1, 1, 1, 1, 0, 2, 2, 1, 0, 2, 0, 2, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Famine relief - too late", EventType.request, EventSubtype.famine, EventAction.toolate,
        PhraseMessage.famine_too_late_reason_p_a,
        [3, 3, 4, 4, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Famine relief - fail", EventType.request, EventSubtype.famine, EventAction.refused,
        PhraseMessage.famine_refuse_reason_p_a,
        [3, 3, 4, 4, 4, 4, 0, 0, 1, 1, 0, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Threat - comply", EventType.request, EventSubtype.city_generic_trouble, EventAction.completed,
        PhraseMessage.threat_comply_reason_p_a,
        [1, 1, 0, 1, 1, 1, 2, 1, 1, 1, 1, 1, 1, 1, 1, 0, 2, 2, 2, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Threat - too late", EventType.request, EventSubtype.city_generic_trouble, EventAction.toolate,
        PhraseMessage.threat_too_late_reason_p_a,
        [3, 3, 4, 4, 4, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 2, 0, 2, 0, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Threat - fail", EventType.request, EventSubtype.city_generic_trouble, EventAction.refused,
        PhraseMessage.threat_refuse_reason_p_a,
        [1, 1, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 1, 1, 1, 2, 0, 0, 1, 0, 2, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Eg. City falls", EventType.city_status_change, EventSubtype.city_fell_to_enemy,
        EventAction.completed, PhraseMessage.eg_city_falls_reason_a,
        [1, 0, 1, 1, 1, 1, 0, 4, 1, 1, 0, 4, 1, 1, 1, 3, 1, 1, 1, 2, 0, 0, 0, 0, 2, 2, 0, 3, 3, 3, 3, 3, 3, 3, 3, 1])
    add_event_reasons("Foreign city conquered", EventType.city_status_change, EventSubtype.foreign_city_conquered,
        EventAction.completed, PhraseMessage.foreign_city_conquered_reason_a,
        [1, 0, 1, 1, 1, 1, 0, 1, 1, 0, 1, 4, 1, 1, 1, 3, 1, 1, 1, 0, 2, 4, 4, 2, 0, 2, 0, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Trade route becomes available", EventType.city_status_change, EventSubtype.new_trade_route,
        EventAction.completed, PhraseMessage.route_opened_reason_a,
        [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 4, 1, 1, 1, 3, 1, 1, 1, 0, 2, 4, 4, 2, 0, 2, 0, 3, 3, 3, 3, 3, 3, 3, 3, 1])
    add_event_reasons("Trade route shuts down", EventType.city_status_change, EventSubtype.lost_trade_route,
        EventAction.completed, PhraseMessage.route_closed_reason_a,
        [1, 1, 0, 0, 0, 0, 1, 4, 1, 1, 1, 4, 1, 1, 1, 3, 1, 1, 1, 2, 0, 4, 4, 0, 2, 0, 2, 3, 3, 3, 3, 3, 3, 3, 3, 1])
    add_event_reasons("Trade city under siege", EventType.city_status_change, EventSubtype.city_under_siege,
        EventAction.completed, PhraseMessage.trade_city_siege_reason_a,
        [0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 4, 1, 1, 1, 3, 1, 1, 1, 2, 0, 0, 0, 0, 2, 0, 2, 3, 3, 3, 3, 3, 3, 3, 3, 1])
    add_event_reasons("Egyptian city saved", EventType.message, EventSubtype.msg_city_saved, EventAction.completed,
        PhraseMessage.eg_city_saved_reason_a,
        [2, 1, 1, 1, 1, 1, 1, 1, 1, 0, 1, 4, 1, 1, 1, 3, 1, 1, 2, 0, 2, 0, 0, 2, 0, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Distant Battle won", EventType.message, EventSubtype.msg_battle_won, EventAction.completed,
        PhraseMessage.battle_won_reason_a,
        [1, 4, 1, 1, 1, 1, 1, 1, 0, 0, 1, 1, 1, 4, 4, 3, 1, 1, 1, 0, 2, 3, 3, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Distant Battle lost", EventType.message, EventSubtype.msg_distant_battle_lost,
        EventAction.completed, PhraseMessage.battle_lost_reason_a,
        [1, 4, 1, 1, 1, 1, 1, 1, 0, 0, 1, 1, 1, 4, 4, 3, 1, 1, 1, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Acknowledgement", EventType.message, EventSubtype.msg_acknowledgement, EventAction.completed,
        PhraseMessage.acknowledgement_reason_a,
        [1, 1, 1, 1, 1, 1, 4, 1, 1, 1, 1, 1, 1, 1, 1, 3, 1, 1, 1, 2, 0, 1, 1, 1, 1, 1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 1])
    add_event_reasons("Foreign army attacks", EventType.invasion, EventInvader.enemy, EventAction.completed,
        PhraseMessage.foreign_army_attacks_you_reason_a,
        [1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 1, 3, 3, 3, 3, 3, 4, 3, 3, 5, 5, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 5])
    add_event_reasons("Egyptian army attacks", EventType.invasion, EventInvader.egypt, EventAction.completed,
        PhraseMessage.eg_city_attacks_you_reason_a,
        [1, 1, 3, 3, 3, 3, 3, 3, 3, 3, 1, 3, 3, 3, 3, 3, 3, 4, 3, 5, 5, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 5])
    add_event_reasons("Pharaoh attacks", EventType.invasion, EventInvader.pharaoh, EventAction.completed,
        PhraseMessage.pharaoh_attacks_you_reason_a,
        [1, 0, 3, 3, 3, 3, 3, 3, 3, 3, 1, 3, 3, 3, 3, 3, 3, 3, 4, 5, 5, 3, 3, 0, 2, 2, 0, 3, 3, 3, 3, 3, 3, 3, 3, 5])
    add_event_reasons("Kingdom rating increases", EventType.reputation_increase, EventAction.completed,
        PhraseMessage.rating_change_reason_i_a,
        [3, 3, 4, 4, 4, 4, 2, 3, 3, 0, 2, 3, 3, 3, 3, 3, 2, 2, 0, 4, 4, 4, 4, 4, 4, 4, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Kingdom rating decreases", EventType.reputation_decrease, EventAction.completed,
        PhraseMessage.rating_change_reason_d_a,
        [4, 4, 4, 4, 4, 4, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 0, 2, 4, 4, 4, 4, 4, 4, 3, 4, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Demand increase", EventType.demand_increase, EventAction.completed,
        PhraseMessage.demand_change_reason_i_a,
        [3, 3, 3, 3, 3, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 0, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3])
    add_event_reasons("Demand decrease", EventType.demand_decrease, EventAction.completed,
        PhraseMessage.demand_change_reason_d_a,
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 2, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3])
    add_event_reasons("Price increase", EventType.price_increase, EventAction.completed,
        PhraseMessage.price_change_reason_i_a,
        [3, 3, 3, 3, 3, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 0, 2, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Price decrease", EventType.price_decrease, EventAction.completed,
        PhraseMessage.price_change_reason_d_a,
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 2, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3])
    add_event_reasons("Wage increase", EventType.wage_increase, EventAction.completed,
        PhraseMessage.wage_change_reason_i_a,
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 2, 3, 3, 0, 2, 4, 4, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Wage decrease", EventType.wage_decrease, EventAction.completed,
        PhraseMessage.wage_change_reason_d_a,
        [3, 3, 3, 3, 3, 0, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 2, 0, 3, 3, 2, 0, 4, 4, 3, 3, 3, 3, 3, 3, 3, 3, 3])
    add_event_reasons("Earthquake", EventType.earthquake, EventAction.completed, PhraseMessage.earthquake_reason_a,
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Stormy seas", EventType.sea_trade_problem, EventAction.completed,
        PhraseMessage.stormy_seas_reason_a,
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Sandstorm", EventType.land_trade_problem, EventAction.completed,
        PhraseMessage.sandstorm_reason_a,
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Contaminated water", EventType.contaminated_water, EventAction.completed,
        PhraseMessage.bad_water_reason_a,
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Gold mine collapses", EventType.gold_mine_collapse, EventAction.completed,
        PhraseMessage.goldmine_cavein_reason_a,
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Flood fails", EventType.failed_flood, EventAction.completed, PhraseMessage.flood_fails_reason_a,
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Flood perfect", EventType.perfect_flood, EventAction.completed,
        PhraseMessage.perfect_flood_reason_a,
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Bedouin attack", EventType.invasion, EventInvader.beduins, EventAction.completed,
        PhraseMessage.bedouin_attacks_you_reason_a,
        [1, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 5, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Gift - refuse", EventType.gift_from_pharaoh, EventAction.refused,
        PhraseMessage.gift_refused_reason_p_a,
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 3, 3, 3, 3, 3, 3, 3, 3, 0, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 2])
    add_event_reasons("Gift - forefeit", EventType.gift_from_pharaoh, EventAction.toolate,
        PhraseMessage.gift_forfeited_reason_p_a,
        [3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0, 3, 3, 3, 3, 3, 3, 3, 3, 0, 2, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 0])
    add_event_reasons("Gift - accept", EventType.gift_from_pharaoh, EventAction.completed,
        PhraseMessage.gift_accepted_reason_p_a,
        [3, 3, 0, 0, 0, 0, 0, 3, 3, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 0, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4])
}
