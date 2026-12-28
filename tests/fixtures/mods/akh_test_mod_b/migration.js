log_info("akhenaten: migration config started")
log_info("[test-marker] akh_test_mod_b migration.js override")

// Fixture for tests/311_mods_order.js: clashes with akh_test_mod/migration.js; this mod sorts later, so it wins.
akh_test_mod_script = "mod_b"

migration {
    set_population_cap: __migration_set_population_cap
    set_unemployments_cap: function(cap) { __migration_set_unemployments_cap(cap.reason, cap.min, cap.max) }
}
