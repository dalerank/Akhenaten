require tests/raids

let RAID = Raid(beast = FigureType.asp, god = God.god_seth, temple = BuildingType.temple_seth,
    feature = "gameplay_seth_asp_raid")

[export]
function run_test() {
    RAID.check_raid_from(RAID.temple, 40)
    set_feature(RAID.feature, false)
    RAID.check_no_raid("without the feature")
    RAID.start_cursed_city(true)
    RAID.check_no_raid("without a temple")
    RAID.check_raid()
}
