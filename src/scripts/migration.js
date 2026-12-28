log_info("akhenaten: migration config started")

migration {
    set_population_cap: __migration_set_population_cap
    set_unemployments_cap: function(cap) { __migration_set_unemployments_cap(cap.reason, cap.min, cap.max) }
}
