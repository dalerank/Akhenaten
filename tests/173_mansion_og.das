require tests/integral_test

// OG mansions: one of the three in a city, groundwater needed, no labor category, the personal savings on show, and an
// enemy who destroys the mansion takes a part of the savings by difficulty. The governor walks out of it (remake).

struct Mansion {
    kind : BuildingType
    size : int
}

let MANSIONS = fixed_array(
    Mansion(kind = BuildingType.personal_mansion, size = 3),
    Mansion(kind = BuildingType.family_mansion, size = 4),
    Mansion(kind = BuildingType.dynasty_mansion, size = 5))

let SAVINGS = 1000
let STOLEN_PERCENT = fixed_array(0, 15, 30, 60, 100)
let SPAWN_DELAY = 32

function check_config() {
    for (mansion in MANSIONS) {
        let params & = unsafe(building_params(mansion.kind))
        check(params.needs.groundwater, "{mansion.kind} needs groundwater")
        check_equal(params.building_size, mansion.size, "the size of {mansion.kind}")
        check_equal(params.labor_category, LaborCategory.none, "the labor category of {mansion.kind}")
    }
}

function governor_comes(mansion : int) : bool {
    for (_ in range(4)) {
        test_building_spawn_figure(mansion)
        let governor = building_at(mansion).slot_figure(BuildingSlot.governor)
        if (governor != null && governor.figure_type == FigureType.governor) {
            return true
        }
    }
    return false
}

[export]
function run_test() {
    test_ensure_city_session()
    check_config()

    for (mansion in MANSIONS) {
        test_destroy_buildings_of_type(mansion.kind)
    }
    test_city_buildings_update_tick()
    set_city_kingdome_personal_savings(SAVINGS)
    let mansion = create_building(BuildingType.personal_mansion, map_center())
    test_city_buildings_update_tick()
    share_mansion_savings()
    for (other in MANSIONS) {
        check(unique_building_built(other.kind), "{other.kind} counts as built")
    }
    check_equal(int(building_at(mansion).tax_income_or_storage), SAVINGS, "the savings on show")

    test_building_force_road_access(mansion)
    test_building_set_figure_spawn_delay(mansion, SPAWN_DELAY)
    check(governor_comes(mansion), "the governor comes out")

    check(test_building_destroy_by_enemy(mansion) != 0, "an enemy destroys the mansion")
    let stolen = SAVINGS * STOLEN_PERCENT[game_difficulty()] / 100
    check_equal(city_kingdome_personal_savings(), SAVINGS - stolen, "the savings left")
}
