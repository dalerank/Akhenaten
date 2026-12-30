log_info("akhenaten: empire started")

empire {
    set_id : __empire_set_id
    set_expanded : __empire_set_expanded
}

empire.get_city = function(city_id) {
    return new EmpireCity(city_id)
}
