log_info("akhenaten: city labor started")

city.labor = extend(__city_labor, {
    calc_fixed_workers_available: __city_labor_calc_fixed_workers_available
    calculate_workers: __city_labor_calculate_workers
    update: __city_labor_update
})
