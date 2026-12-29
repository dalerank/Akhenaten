require tests/integral_test

// Every house type takes LaborCategory.house from house.das (a misspelled key once left them at 0).

let houses = fixed_array(
    BuildingType.house_crude_hut, BuildingType.house_sturdy_hut, BuildingType.house_meager_shanty,
    BuildingType.house_common_shanty, BuildingType.house_rough_cottage, BuildingType.house_ordinary_cottage,
    BuildingType.house_modest_homestead, BuildingType.house_spacious_homestead, BuildingType.house_modest_apartment,
    BuildingType.house_spacious_apartment, BuildingType.house_common_residence, BuildingType.house_spacious_residence,
    BuildingType.house_elegant_residence, BuildingType.house_fancy_residence, BuildingType.house_common_manor,
    BuildingType.house_spacious_manor, BuildingType.house_elegant_manor, BuildingType.house_stately_manor,
    BuildingType.house_modest_estate, BuildingType.house_palatial_estate
)

[export]
function run_test() {
    for (house in houses) {
        check_equal(building_static_labor_category(house), int(LaborCategory.house), "the labor category of {house}")
    }
}
