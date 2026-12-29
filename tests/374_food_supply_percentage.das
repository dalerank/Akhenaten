require tests/integral_test

// OG city/food_supply.c city_resource_food_supply_percentage: harvests (floodplain x48, meadow x64) / 10,
// ranches at 80%, plus hunting, fishing and imports, times 100 over the consumption percentage (25, 20 blessed).

struct FoodSources {
    floodplain : int
    meadow : int
    ranch : int
    hunting : int
    fishing : int
    imports : int
    consumption : int = 25
}

function percentage_of(food : FoodSources) : int {
    return test_food_supply_percentage_of(food.floodplain, food.meadow, food.ranch, food.hunting, food.fishing,
        food.imports, food.consumption)
}

function city_sources() : FoodSources {
    return FoodSources(floodplain = test_food_supply_source("floodplain_produce"),
        meadow = test_food_supply_source("meadow_produce"),
        ranch = test_food_supply_source("ranch_food"),
        hunting = test_food_supply_source("hunting_food"),
        fishing = test_food_supply_source("fishing_food"),
        imports = test_food_supply_source("import_food"),
        consumption = test_food_supply_source("consumption_percentage"))
}

function check_percentage(food : FoodSources; want : int; what : string) {
    check_equal(percentage_of(food), want, "the food supply, {what}")
}

function check_farm(fertility : int; blessed : bool; want : int) {
    check_equal(test_food_supply_farm_produce(fertility, 10, blessed), want,
        "the harvest at fertility {fertility}, blessed {blessed}")
}

[export]
function run_test() {
    check_percentage(FoodSources(), 0, "no food")
    check_percentage(FoodSources(floodplain = 10), 192, "floodplain")
    check_percentage(FoodSources(meadow = 10), 256, "meadow")
    check_percentage(FoodSources(ranch = 40), 128, "a ranch at 80%")
    check_percentage(FoodSources(imports = 100, consumption = 20), 500, "imports, blessed")
    check_percentage(FoodSources(hunting = 30, fishing = 20), 200, "hunting and fishing")
    check_percentage(FoodSources(floodplain = 3, hunting = 1), 60, "3 * 48 / 10 + 1 = 15.4 is 15 before the percentage")

    check_farm(99, false, 16)
    check_farm(99, true, 32)
    check_farm(0, false, 1)
    check_farm(50, false, 8)

    test_reload_city_session()
    let empty = city_sources()
    check_equal(empty.ranch, 0, "ranches of an empty city")
    check_equal(empty.meadow, 0, "meadow farms of an empty city")
    check_equal(empty.floodplain, 0, "floodplain farms of an empty city")
    check_equal(empty.consumption, 25, "the consumption percentage")
    check_equal(city_food_supply_percentage(), (empty.imports + empty.hunting + empty.fishing) * 4, "an empty city")

    let ranch = create_building(BuildingType.cattle_ranch)
    check_equal(city_sources().ranch, 0, "a ranch without workers")
    let workers = int(building_at(ranch).max_workers)
    test_building_set_workers(ranch, workers)
    set_building_property(ranch, "progress", 10)
    let food = city_sources()
    check(food.ranch > 0, "a working ranch gives food")
    check_equal(food.ranch, workers * 16 / 4, "a working ranch")
    check_equal(city_food_supply_percentage(), percentage_of(food), "the percentage of the city")
}
