log_info("akhenaten: city labor started")

function get_labor_category(index) {
    return {
        __property_getter: function(property) { return __city_get_labor_category_property(index, property) }
        @workers_needed { }
        @workers_allocated { }
        @priority { }
    }
}

city.labor = extend(__city_labor, {
    get_category: get_labor_category
    set_priority: __city_labor_set_priority
    calc_fixed_workers_available: __city_labor_calc_fixed_workers_available
    calculate_workers: __city_labor_calculate_workers
    update: __city_labor_update
})
