require tests/integral_test

// Local cults and the festival calendar (Enhanced, default off): a calendar rite gives a farm bonus, a cult is
// active only with its altar, a cult festival appeases it and a craft theme gives a craft bonus.

let CALENDAR = "gameplay_enhanced_festival_calendar"
let CULTS = "gameplay_enhanced_local_cults"
let ANUBIS = 1
let HARVEST_THEME = 1
let CRAFT_THEME = 3
let ANUBIS_ALTAR = BuildingType.temple_complex_altar_anubis

[export]
function run_test() {
    test_ensure_city_session()
    for (feature in fixed_array(CALENDAR, CULTS)) {
        check(!game_feature_default_bool(feature), "{feature} is off by default")
        set_feature(feature, true)
    }

    city_local_cults_unlock_all()
    city_local_cults_refresh()
    set_city_local_cults_farm_bonus_months(0u)
    set_city_local_cults_last_rite_year(-1)
    set_city_local_cults_last_rite_month(255u)
    set_city_local_cults_last_rite_index(255u)
    test_simtime_set_month(6)
    city_local_cults_advance_month()
    check(city_local_cults_farm_bonus_months() >= 1u, "a calendar rite gives a farm bonus")

    city_local_cults_set_unlocked(ANUBIS, true)
    city_local_cults_refresh()
    check(!city_local_cults_is_active(ANUBIS), "Anubis sleeps without an altar")
    allow_building(ANUBIS_ALTAR)
    create_building(ANUBIS_ALTAR, map_center())
    city_local_cults_refresh()
    check(city_local_cults_is_active(ANUBIS), "Anubis wakes with an altar")

    city_local_cults_apply_cult_festival(ANUBIS, HARVEST_THEME)
    check(city_local_cults_appeased_months(ANUBIS) >= 1, "a festival appeases Anubis")
    set_city_local_cults_craft_bonus_months(0u)
    city_local_cults_apply_theme(CRAFT_THEME, 2)
    check(city_local_cults_craft_bonus_months() >= 1u, "a craft theme gives a craft bonus")
}
