require tests/integral_test

[export]
function run_test() {
    for (monument in fixed_array(BuildingType.small_mudbrick_pyramid, BuildingType.small_stepped_pyramid,
        BuildingType.small_mastaba, BuildingType.sphinx)) {
        check_equal(building_static_guild_worker_terrain(monument), int(TerrainUsage.prefer_roads),
            "the way of a carpenter to {monument}")
    }
    for (monument in fixed_array(BuildingType.sun_temple, BuildingType.caesareum, BuildingType.alexandria_library,
        BuildingType.pharos_lighthouse, BuildingType.mausoleum)) {
        check_equal(building_static_guild_worker_terrain(monument), int(TerrainUsage.any),
            "the way of a carpenter to {monument}")
    }
}
