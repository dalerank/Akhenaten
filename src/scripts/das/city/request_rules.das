module request_rules

[config_table]
function scenario_request_rules(var rules : scenario_request_rules_t) {
    with (rules) {
        reminder_months = 6
        overdue_months = 24
        ignored_kingdom_penalty = 3
        troops_months_default = 12
        troops_return_early_months = 2
        travel_months_default = 12
        months_margin_min = 4
        months_margin_choices = 5
        troops_loss.add(below_percent = 10, losses = 70)
        troops_loss.add(below_percent = 25, losses = 50)
        troops_loss.add(below_percent = 50, losses = 25)
        troops_loss.add(below_percent = 75, losses = 15)
        troops_loss.add(below_percent = 100, losses = 10)
        troops_loss.add(below_percent = 150, losses = 5)
    }
}
