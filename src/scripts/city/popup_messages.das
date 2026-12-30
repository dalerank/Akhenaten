module popup_messages

[on_load]
function load_popup_categories() {
    add_popup_category(PopupMessageCategory.flood, "nilometer flood predictions", [
        "message_perfect_inundation", "message_excellent_inundation", "message_good_inundation",
        "message_mediocre_inundation", "message_poor_inundation", "message_no_inundation",
        "message_mediocre_inundation_seers", "message_poor_inundation_seers"
    ])
    add_popup_category(PopupMessageCategory.population, "population milestones", [
        "message_population_milestone_100", "message_population_milestone_500", "message_population_milestone_1000",
        "message_population_milestone_2000", "message_population_milestone_3000",
        "message_population_milestone_5000", "message_population_milestone_10000",
        "message_population_milestone_15000", "message_population_milestone_20000",
        "message_population_milestone_25000"
    ])
    add_popup_category(PopupMessageCategory.compliance, "a request can now be fulfilled", [
        "message_compliance_now_possible", "message_storage_yards_ready_to_fulfill_request"
    ])
    add_popup_category(PopupMessageCategory.festivals, "festivals held", [
        "message_common_festival", "message_lavish_festival", "message_grand_festival"
    ])
    add_popup_category(PopupMessageCategory.minor_blessings, "minor blessings from the gods", [
        "message_small_blessing_from_osiris", "message_minor_blessing_from_ra", "message_minor_blessing_from_ptah",
        "message_minor_blessing_from_seth", "message_small_blessing_from_bast",
        "message_minor_blessing_trading_from_ra"
    ])
    add_popup_category(PopupMessageCategory.price, "trade price changes", [
        "message_price_increased", "message_price_decreased"
    ])
    add_popup_category(PopupMessageCategory.trade_level, "trade level changes", [
        "message_increased_trading", "message_decreased_trading", "message_trade_stopped"
    ])
    add_popup_category(PopupMessageCategory.wage, "kingdom wage changes", [
        "message_kingdome_raises_wages", "message_kingdome_lowers_wages"
    ])
    add_popup_category(PopupMessageCategory.disease, "disease outbreaks", [
        "message_disease", "message_disease_strikes"
    ])
    add_popup_category(PopupMessageCategory.malaria, "malaria outbreaks", ["message_malaria"])
    add_popup_category(PopupMessageCategory.employees, "employees needed", ["message_employees_needed"])
}
