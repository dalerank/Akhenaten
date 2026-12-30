require tests/raids

let RAID = Raid(beast = FigureType.lion, god = God.god_bast, temple = BuildingType.temple_bast,
    feature = "gameplay_bast_lion_raid")

[export]
function run_test() {
    RAID.check_raid_from(RAID.temple, 1)
    set_feature(RAID.feature, false)
    RAID.check_no_raid("without the feature")

    RAID.start_cursed_city(true)
    RAID.check_no_raid("without a temple")
    let house = create_building(BuildingType.house_crude_hut)
    RAID.curse()
    check_equal(test_count_figures(RAID.beast), 0, "lions in a city with a house")
    check(building_at(house) == null, "the curse destroys the house")

    RAID.check_raid_from(BuildingType.temple_complex_bast, 1)
    RAID.check_raid()
}
