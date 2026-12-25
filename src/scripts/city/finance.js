log_info("akhenaten: city finance started")

palace_treasury_shares {
  tax_collector_weight : 2
  courthouse_weight : 3
  palace_weight : 50
}

finance_rules {
  ra_complex_interest_reduction : 5
  kingdom_wages_min : 5
  kingdom_wages_max : 45
}

// tax_percentage: percent of the taxed amount the city keeps, per difficulty (OG 50 on all; a mission
// may override it).
finance_tax_rules {
  tax_percentage [50, 50, 50, 50, 50]
  initial_tax_rate : 9
  min_tax_rate : 0
  max_tax_rate : 25
}

function make_finance_year(current) {
    return {
        __property_getter: function(property) { return __city_finance_overview(property, current) }
        income: make_finance_income(current)
        expenses: make_finance_expenses(current)
        @net_in_out { }
        @balance { }
    }
}

function make_finance_income(current) {
    return {
        __property_getter: function(property) { return __city_finance_income(property, current) }
        @taxes { }
        @exports { }
        @donated { }
        @gold_delivered { }
        @total { }
    }
}

function make_finance_expenses(current) {
    return {
        __property_getter: function(property) { return __city_finance_expenses(property, current) }
        @imports { }
        @wages { }
        @construction { }
        @interest { }
        @salary { }
        @stolen { }
        @tribute { }
        @requests_and_festivals { }
        @total { }
    }
}

city.finance = extend(__city_finance, {
    @treasury { get: __city_finance_treasury }
    @is_out_of_money { get: __city_finance_is_out_of_money }

    this_year : make_finance_year(true)
    last_year : make_finance_year(false)
})



