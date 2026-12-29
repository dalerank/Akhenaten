require tests/tombs

[export]
function run_test() {
    start_monument_city()
    let medium = place_royal_tomb(BuildingType.medium_royal_tomb, TOMB_SITE, 158)
    let small = place_royal_tomb(BuildingType.small_royal_tomb, int2(40, 80), 167)
    check(medium < small, "the medium tomb {medium} is older than the small one {small}")
    cut_first_chamber(medium)
    cut_first_chamber(small)

    let guild = test_building_place(BuildingType.artisans_guild, map_center())
    check_building_placed(guild, BuildingType.artisans_guild)
    stock_guild(guild, int(building_at(guild).max_workers), 100, 0)
    test_building_spawn_figure(guild)
    let artisan = guild_artisan(guild)
    check(artisan != 0, "the guild sends an artisan")
    check_equal(part_worker(medium, 0), artisan, "the artisan in the older tomb")
    check_equal(part_worker(small, 0), 0, "the artisan in the younger tomb")
}
