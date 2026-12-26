module finance_rules

[config_table]
function palace_treasury_shares(var shares : palace_treasury_shares_t) {
    with (shares) {
        tax_collector_weight = 2
        courthouse_weight = 3
        palace_weight = 50
    }
}

[config_table]
function finance_rules(var rules : finance_rules_t) {
    with (rules) {
        ra_complex_interest_reduction = 5
        kingdom_wages_min = 5
        kingdom_wages_max = 45
    }
}

[config_table]
function finance_tax_rules(var rules : finance_tax_rules_t) {
    with (rules) {
        tax_percentage.set(50, 50, 50, 50, 50)
        initial_tax_rate = 9
        min_tax_rate = 0
        max_tax_rate = 25
    }
}
