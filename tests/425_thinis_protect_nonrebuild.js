// Mission 23 protect: Osiris temple complex + mansions are map-only (non-rebuildable).
function run_test() {
    __game_load_mission(23)
    __test_signal_ready()
}

function check_valid() {
    if (__scenario_building_allowed(BUILDING_TEMPLE_COMPLEX_OSIRIS)) {
        __log_info_native('[test:425] FAIL: temple complex Osiris must not be rebuildable')
        return false
    }
    if (__scenario_building_allowed(BUILDING_FAMILY_MANSION)) {
        __log_info_native('[test:425] FAIL: family mansion must not be rebuildable')
        return false
    }
    if (__scenario_building_allowed(BUILDING_PERSONAL_MANSION)) {
        __log_info_native('[test:425] FAIL: personal mansion must not be rebuildable')
        return false
    }
    // Upgrades for the pre-placed complex stay allowed.
    if (!__scenario_building_allowed(BUILDING_TEMPLE_COMPLEX_ALTAR_AMON)) {
        __log_info_native('[test:425] FAIL: Osiris altar upgrade should be allowed')
        return false
    }
    if (!__scenario_building_allowed(BUILDING_TEMPLE_COMPLEX_ORACLE_THOTH)) {
        __log_info_native('[test:425] FAIL: Osiris oracle upgrade should be allowed')
        return false
    }
    return true
}
