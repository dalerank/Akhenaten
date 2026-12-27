log_info("akhenaten: city finance started")

city.finance = extend(__city_finance, {
    @treasury { get: __city_finance_treasury }

    this_year {
        income {
            __property_getter: function(property) { return __city_finance_income(property, true) }
            @gold_delivered { }
        }
    }
})
