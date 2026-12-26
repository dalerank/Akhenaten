module food_supply

[config_table]
function city_food_supply_rules(var rules : city_food_supply_rules_t) {
    with (rules) {
        food_farms.set([
            BuildingType.grain_farm, BuildingType.lettuce_farm, BuildingType.pomegranates_farm,
            BuildingType.chickpeas_farm, BuildingType.figs_farm, BuildingType.grain_meadow_farm,
            BuildingType.lettuce_meadow_farm, BuildingType.pomegranates_meadow_farm,
            BuildingType.chickpeas_meadow_farm, BuildingType.figs_meadow_farm
        ])
        farm_produce_per_worker_pct = 16
        farm_fertility_max = 99
        farm_produce_scale = 10
        floodplain_farm_food_factor = 48
        meadow_farm_food_factor = 64
        harvest_food_divisor = 10
        ranch_food_factor = 16
        ranch_food_divisor = 4
        ranch_food_percentage = 80
        import_amount_per_load = 100
        months_per_year = 12
        food_per_cart = 100
        consumption_percentage = 25
        blessed_consumption_percentage = 20
    }
}
