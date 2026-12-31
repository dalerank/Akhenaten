module government_panels

require engine_natives

function religion_panel() {
    if (!imgui_tree_node("Religion")) {
        return
    }
    imgui_begin_table("split")
    imgui_tree_row(MAX_GODS, "Religion", true) $() {
        religion_rows()
    }
    for (id in range(MAX_GODS)) {
        imgui_tree_row(id, city_god_name(id), true) $() {
            god_rows(id)
        }
    }
    imgui_end_table()
    imgui_tree_pop()
}

function religion_rows() {
    var religion & = unsafe(religion_fields())
    let least = religion.least_happy_god
    show_row("least_happy_god", "{city_god_name(least)} [{least}]")
    edit_row("angry_message_delay", religion.angry_message_delay)
    edit_row("bast_curse_active", religion.bast_curse_active)
    edit_row("ra_150_export_profits_months_left", religion.ra_150_export_profits_months_left)
    edit_row("ra_harshly_reduced_trading_months_left", religion.ra_harshly_reduced_trading_months_left)
    edit_row("ra_no_traders_months_left", religion.ra_no_traders_months_left)
    edit_row("ra_slightly_reduced_trading_months_left", religion.ra_slightly_reduced_trading_months_left)
    edit_row("ra_slightly_increased_trading_months_left", religion.ra_slightly_increased_trading_months_left)
    edit_row("seth_crush_enemy_troops", religion.seth_crush_enemy_troops)
    edit_row("seth_protect_player_troops_months", religion.seth_protect_player_troops_months)
    edit_row("osiris_double_farm_yield_days", religion.osiris_double_farm_yield_days)
    edit_row("osiris_double_farm_yield_used", religion.osiris_double_farm_yield_used)
    edit_row("osiris_flood_will_destroy_active", religion.osiris_flood_will_destroy_active)
    edit_row("coverage_common", religion.coverage_common)
}

function god_rows(id : int) {
    var state & = unsafe(god_state(id))
    show_row("type", id)
    edit_row("mood", state.mood)
    edit_row("target_mood", state.target_mood)
    edit_row("wrath_bolts", state.wrath_bolts)
    edit_row("happy_ankhs", state.happy_ankhs)
    edit_row("blessing_done", state.blessing_done)
    edit_row("curse_done", state.curse_done)
    edit_row("months_since_festival", state.months_since_festival)
    edit_row("unused1", state.unused1)
    edit_row("unused2", state.unused2)
    edit_row("unused3", state.unused3)
    show_row("is_known", state.is_known)
    edit_row("coverage", unsafe(religion_fields()).coverage[id])
}

function kingdom_panel() {
    if (!imgui_tree_node("Kingdome")) {
        return
    }
    var state & = unsafe(kingdom_fields())
    imgui_begin_table("Kingdome")
    edit_row("rating", state.rating)
    edit_row("rating_last_year", state.rating_last_year)
    edit_row("rating_cap", state.rating_cap)
    show_row("kingdom_change", uint8(kingdom().kingdom_change))
    edit_row("months_since_gift", state.months_since_gift)
    edit_row("gift_overdose_penalty", state.gift_overdose_penalty)
    edit_row("donate_amount", state.donate_amount)
    edit_row("personal_savings", state.personal_savings)
    edit_row("player_rank", state.player_rank)
    edit_row("salary_rank", state.salary_rank)
    edit_row("salary_amount", state.salary_amount)
    edit_row("months_in_debt", state.months_in_debt)
    edit_row("years_in_debt", state.years_in_debt)
    edit_row("bailout_taken", state.bailout_taken)
    edit_row("bailout_refused_message_shown", state.bailout_refused_message_shown)
    edit_row("kingdom_salary_penalty", state.kingdom_salary_penalty)
    edit_row("kingdom_milestone_penalty", state.kingdom_milestone_penalty)
    edit_row("kingdom_ignored_request_penalty", state.kingdom_ignored_request_penalty)
    edit_row("invasion.count", state.invasion.count)
    edit_row("invasion.size", state.invasion.size)
    edit_row("invasion.soldiers_killed", state.invasion.soldiers_killed)
    edit_row("invasion.warnings_given", state.invasion.warnings_given)
    edit_row("invasion.days_until_invasion", state.invasion.days_until_invasion)
    edit_row("invasion.duration_day_countdown", state.invasion.duration_day_countdown)
    edit_row("invasion.retreat_message_shown", state.invasion.retreat_message_shown)
    edit_row("invasion.favour_only", state.invasion.favour_only)
    edit_row("invasion.cheated", state.invasion.cheated)
    imgui_end_table()
    imgui_tree_pop()
}
