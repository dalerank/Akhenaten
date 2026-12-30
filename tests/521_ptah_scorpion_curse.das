require tests/raids

let RAID = Raid(beast = FigureType.scorpion, god = God.god_ptah, temple = BuildingType.temple_ptah,
    feature = "gameplay_ptah_scorpion_raid")

[export]
function run_test() {
    RAID.check_raid_from(RAID.temple, 40)
    set_feature(RAID.feature, false)
    RAID.check_no_raid("without the feature")
    RAID.start_cursed_city(true)
    RAID.check_no_raid("without a temple")
    RAID.check_raid()
}
