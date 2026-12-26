log_info("akhenaten: city finance started")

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



