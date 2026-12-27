module m_131_cataract

require mission_base

// Mission 131 — Cataract (Cleopatra map Cataract.map), custom mission. Rank 0 (Village Elder).
//
// - A placeholder: only houses and roads can be built. The selection text promises a monument, but none is configured.
[mission(id = 131)]
struct Cataract : MissionBase {
    function config(var m : mission_config_t) {
        m.title = "Cataract"

        m.player_rank = 0
        m.initial_funds.set(7500, 5000, 3750, 2500, 2000)
        m.rescue_loans.set(7500, 5000, 3750, 2500, 2000)
        m.env.gods_least_mood = 50
        m.env.hide_nilometer = true

        m.goals.housing_count = 6
        m.goals.housing_level = 2

        m.buildings.set([BuildingType.house_crude_hut, BuildingType.clear_land, BuildingType.road])
    }
}
