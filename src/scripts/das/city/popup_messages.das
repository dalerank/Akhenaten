module popup_messages

[config_table]
function popup_message_categories(var categories : popup_message_category_t_list_12) {
    categories.add(category = PopupMessageCategory.flood, hint = "nilometer flood predictions", messages = [
        "message_perfect_inundation", "message_excellent_inundation", "message_good_inundation",
        "message_mediocre_inundation", "message_poor_inundation", "message_no_inundation",
        "message_mediocre_inundation_seers", "message_poor_inundation_seers"
    ])
    categories.add(category = PopupMessageCategory.population, hint = "population milestones", messages = [
        "message_population_milestone_100", "message_population_milestone_500", "message_population_milestone_1000",
        "message_population_milestone_2000", "message_population_milestone_3000",
        "message_population_milestone_5000", "message_population_milestone_10000",
        "message_population_milestone_15000", "message_population_milestone_20000",
        "message_population_milestone_25000"
    ])
    categories.add(category = PopupMessageCategory.compliance, hint = "a request can now be fulfilled", messages = [
        "message_compliance_now_possible", "message_storage_yards_ready_to_fulfill_request"
    ])
    categories.add(category = PopupMessageCategory.kingdom,
        hint = "kingdom requests, set by the scenario events that post them")
    categories.add(category = PopupMessageCategory.festivals, hint = "festivals held", messages = [
        "message_common_festival", "message_lavish_festival", "message_grand_festival"
    ])
    categories.add(category = PopupMessageCategory.minor_blessings, hint = "minor blessings from the gods", messages = [
        "message_small_blessing_from_osiris", "message_minor_blessing_from_ra", "message_minor_blessing_from_ptah",
        "message_minor_blessing_from_seth", "message_small_blessing_from_bast",
        "message_minor_blessing_trading_from_ra"
    ])
    categories.add(category = PopupMessageCategory.price, hint = "trade price changes", messages = [
        "message_price_increased", "message_price_decreased"
    ])
    categories.add(category = PopupMessageCategory.trade_level, hint = "trade level changes", messages = [
        "message_increased_trading", "message_decreased_trading", "message_trade_stopped"
    ])
    categories.add(category = PopupMessageCategory.wage, hint = "kingdom wage changes", messages = [
        "message_kingdome_raises_wages", "message_kingdome_lowers_wages"
    ])
    categories.add(category = PopupMessageCategory.disease, hint = "disease outbreaks", messages = [
        "message_disease", "message_disease_strikes"
    ])
    categories.add(category = PopupMessageCategory.malaria, hint = "malaria outbreaks", messages = ["message_malaria"])
    categories.add(category = PopupMessageCategory.employees, hint = "employees needed", messages = ["message_employees_needed"])
}
