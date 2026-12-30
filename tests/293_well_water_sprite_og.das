require tests/land

let WELL_IMAGES = 23

function check_water(well : int; animation : string; what : string) {
    test_building_update_day(well)
    check_equal(building_at(well).play_animation, animation != "", "the water of a well {what}")
    check_equal(string(test_building_anim_key(well)), animation, "the animation of a well {what}")
}

function check_water_place(animation : string; base_offset : int) {
    let base = image_id(Pack.general, WELL_IMAGES, base_offset)
    let height = image_size(base).y
    if (height > 0) {
        let sprite = test_image_animation_offset(base)
        check_equal(test_building_anim_pos(BuildingType.well, animation), sprite + int2(0, 30 - height),
            "the place of the water {animation}")
    }
}

[export]
function run_test() {
    start_city()
    let tile = map_center()
    map_terrain_add(tile, TERRAIN_GROUNDWATER)
    let well = test_building_place(BuildingType.well, tile)
    check_building_placed(well, BuildingType.well)
    check_water(well, "", "without houses")
    create_building(BuildingType.house_crude_hut, tile + int2(3, 0))
    check_water(well, "", "with a house in 3 tiles")

    let houses = fixed_array(create_building(BuildingType.house_crude_hut, tile + int2(1, 0)),
        create_building(BuildingType.house_crude_hut, tile + int2(0, 2)))
    check_water(well, "base_work", "with empty lots")
    for (house in houses) {
        test_house_add_population(house, 5)
    }
    for (day in range(5)) {
        for (house in houses) {
            test_building_update_day(house)
        }
        check_water(well, "base_work", "with people on the day {day}")
    }

    building_at(well).set_flag(BuildingFlag.fancy, true)
    test_building_call(well, "update_graphic")
    check_equal(string(test_building_anim_key(well)), "fancy_work", "the animation of a fancy well")
    building_at(well).set_flag(BuildingFlag.fancy, false)

    test_house_set_water_supply(houses[0], 1)
    check_water(well, "base_work", "with one house supplied")
    test_house_set_water_supply(houses[1], 1)
    check_water(well, "", "with all houses supplied")

    check_water_place("base_work", 0)
    check_water_place("fancy_work", 2)
}
