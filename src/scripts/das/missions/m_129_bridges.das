module m_129_bridges

require mission_base

// Mission 129 — Bridges (Cleopatra map Bridges.map), custom mission. Rank 0 (Village Elder).
//
// - The building flags of the map turn off the fishing wharf, granary, well and water supply; they are allowed here
//   because the city sells fish and the map has 8 fishing points.
// - The army of Pharaoh comes from point 9, a sea point, with 9 warships. No invasion point is listed, so it sails from
//   the map exit.
// - Its size and year 25 come from the event of the map; the "20 years" of the subtitle is the text of the map.
[mission(id = 129)]
struct Bridges : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Bridges"

        m.player_rank = 0
        m.initial_funds.set(15000, 10000, 7500, 5000, 4000)
        m.rescue_loans.set(0, 0, 0, 0, 0)
        m.debt_interest.set(1, 3, 5, 8, 10)
        m.env.hide_nilometer = true

        m.goals.monuments = 13
        m.goals.housing_count = 0
        m.goals.housing_level = 10

        m.buildings.set([
            BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road, BuildingType.roadblock,
            BuildingType.firehouse, BuildingType.architect_post, BuildingType.police_station, BuildingType.well,
            BuildingType.water_supply, BuildingType.dentist, BuildingType.physician, BuildingType.mortuary,
            BuildingType.water_lift, BuildingType.stonemasons_guild, BuildingType.carpenters_guild,
            BuildingType.artisans_guild, BuildingType.work_camp, BuildingType.small_statue,
            BuildingType.medium_statue, BuildingType.large_statue, BuildingType.plaza, BuildingType.pottery_workshop,
            BuildingType.jewels_workshop, BuildingType.weaponsmith, BuildingType.courthouse,
            BuildingType.personal_mansion, BuildingType.family_mansion, BuildingType.dynasty_mansion,
            BuildingType.bazaar, BuildingType.granary, BuildingType.storage_yard, BuildingType.dock,
            BuildingType.temple_ra, BuildingType.shrine_ra, BuildingType.clay_pit, BuildingType.gold_mine,
            BuildingType.copper_mine, BuildingType.gemstone_mine, BuildingType.stone_quarry,
            BuildingType.limestone_quarry, BuildingType.granite_quarry, BuildingType.sandstone_quarry,
            BuildingType.reed_gatherer, BuildingType.wood_cutters, BuildingType.ferry, BuildingType.low_bridge,
            BuildingType.shipwright, BuildingType.fishing_wharf, BuildingType.scribal_school, BuildingType.booth,
            BuildingType.juggler_school, BuildingType.bandstand, BuildingType.conservatory, BuildingType.pavillion,
            BuildingType.dance_school, BuildingType.senet_house, BuildingType.mud_wall, BuildingType.small_obelisk,
            BuildingType.large_obelisk
        ])

        m.entry_point = int2(54, 122)
        m.exit_point = int2(69, 137)
        m.river_entry_point = int2(41, 30)
        m.river_exit_point = int2(49, 117)
        m.disembark_points.set([(63, 118)])
        m.fishing_points.set([(17, 69), (39, 70), (55, 73), (84, 73), (98, 76), (127, 73), (63, 29), (76, 106)])
    }

    function empire(var m : mission_config_t) {
        m.cities.add(name = "Djedu", kind = EmpireCity.ours, idx = 10, pos = int2(529, 391),
            produces = [Resource.fish, Resource.clay, Resource.timber, Resource.granite, Resource.copper])
        m.cities.add(name = "Abu", kind = EmpireCity.egyptian, idx = 0, pos = int2(1171, 198))
    }

    function timeline(var t : mission_timeline_t) {
        t.empire_map = 1
        t.empire_access = EmpireAccess.open

        t.empty_event_list = true

        t.raids.add(key = "i0", id = 1, year = 25, month = Month.january, invader = EventInvader.pharaoh, size = 16,
            months = 1, point = 9, target = EventAttack.best_buildings, warships = 9)
    }
}
