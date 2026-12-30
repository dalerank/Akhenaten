module migration_rules

[config_table]
function migration_defaults(var rules : city_migration_defaults_t) {
    with (rules) {
        max_immigration_amount_per_batch = uint8(4)
        max_emigration_amount_per_batch = uint8(4)
        max_newcomers_per_update = uint8(12)
        max_leftovers_per_update = uint8(12)
    }
}

[on_load]
function load_migration_by_sentiment() {
    add_migration_by_sentiment(71, 100)
    add_migration_by_sentiment(61, 75)
    add_migration_by_sentiment(50, 50)
    add_migration_by_sentiment(41, 0)
    add_migration_by_sentiment(31, -10)
    add_migration_by_sentiment(21, -25)
    add_migration_by_sentiment(0, -50)
}

[on_load]
function load_migration_by_unemployment() {
    add_migration_by_unemployment(100, -240)
    add_migration_by_unemployment(90, -220)
    add_migration_by_unemployment(80, -200)
    add_migration_by_unemployment(70, -180)
    add_migration_by_unemployment(60, -160)
    add_migration_by_unemployment(50, -140)
    add_migration_by_unemployment(40, -120)
    add_migration_by_unemployment(30, -100)
    add_migration_by_unemployment(25, -80)
    add_migration_by_unemployment(20, -40)
    add_migration_by_unemployment(15, -20)
    add_migration_by_unemployment(10, -10)
    add_migration_by_unemployment(0, 0)
}
