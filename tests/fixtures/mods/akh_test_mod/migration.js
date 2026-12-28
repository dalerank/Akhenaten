log_info("akhenaten: migration config started")
log_info("[test-marker] akh_test_mod migration.js override")

// Fixture: the same file as src/scripts/migration.js plus this global, so the override is visible.
akh_test_mod_script = "mod"

migration {
    set_population_cap: __migration_set_population_cap
    set_unemployments_cap: function(cap) { __migration_set_unemployments_cap(cap.reason, cap.min, cap.max) }
}
