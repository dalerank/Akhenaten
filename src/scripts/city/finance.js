log_info("akhenaten: city finance started")

city.finance = extend(__city_finance, {
    @treasury { get: __city_finance_treasury }
})
