// Chariots workshop (OG chariot maker): 4x4, military labor, timber is the only input.
// gameplay_chariots_workshop_needs_weapons adds weapons as a second input.
// Building JS wrappers can cache property values — re-fetch via city.get_building(bid).

var __test281_ok = false
var __test281_feat_prev = false

function test281_fail(msg) {
    __log_info_native('[test:281] FAIL: ' + msg)
    game_features.set('gameplay_chariots_workshop_needs_weapons', __test281_feat_prev)
    __test_signal_ready()
}

function test281_place() {
    var bid = test_building_place(BUILDING_CHARIOTS_WORKSHOP, -1, -1)
    if (!bid) {
        test281_fail('place failed')
    }
    __test_building_set_workers(bid, 20)
    return bid
}

function test281_animates(bid) {
    var b = city.get_building(bid)
    b.play_animation = true
    __test_building_call(bid, 'update_animation')
    return city.get_building(bid).play_animation
}

function test281_empty(bid) {
    var b = city.get_building(bid)
    b.consume_resource(RESOURCE_TIMBER, b.stored_resource(RESOURCE_TIMBER))
    b.consume_resource(RESOURCE_WEAPONS, b.stored_resource(RESOURCE_WEAPONS))
}

function run_test() {
    __log_info_native('[test:281] chariots workshop OG rules')
    __test281_feat_prev = !!game_features.gameplay_chariots_workshop_needs_weapons
    game_features.set('gameplay_chariots_workshop_needs_weapons', false)
    test_reload_city_session('data/default.map')
    __test_set_treasury(10000)

    var bid = test281_place()
    if (!bid) {
        return
    }
    var b = city.get_building(bid)
    if (b.size != 4) {
        return test281_fail('size=' + b.size + ' expected 4')
    }
    if (b.second_material != 'none') {
        return test281_fail('OG second input=' + b.second_material + ' expected none')
    }
    if (__building_static_labor_category(BUILDING_CHARIOTS_WORKSHOP) != LABOR_CATEGORY_MILITARY) {
        return test281_fail('labor category=' + __building_static_labor_category(BUILDING_CHARIOTS_WORKSHOP))
    }
    __log_marker('test281_og_footprint_and_inputs')

    var views_before = __test_sound_city_channel_views(__test_sound_city_channel("chariots_workshop"))
    var channel = __test_sound_city_mark_building(bid, 4)
    if (channel != __test_sound_city_channel("chariots_workshop")) {
        return test281_fail('sound channel=' + channel)
    }
    var views_marked = __test_sound_city_channel_views(__test_sound_city_channel("chariots_workshop"))
    if (views_marked != views_before + 4) {
        return test281_fail('city sound views ' + views_before + ' -> ' + views_marked)
    }
    __test_sound_city_decay_views()
    var views_decayed = __test_sound_city_channel_views(__test_sound_city_channel("chariots_workshop"))
    if (views_decayed != ((views_marked / 2) | 0)) {
        return test281_fail('city sound decay skipped the channel: ' + views_marked + ' -> ' + views_decayed)
    }
    __log_marker('test281_city_sound_channel')

    if (test281_animates(bid)) {
        return test281_fail('animates without timber')
    }
    city.get_building(bid).consume_resource(RESOURCE_TIMBER, -100)
    if (!test281_animates(bid)) {
        return test281_fail('stopped with timber only (OG needs no weapons)')
    }
    __log_marker('test281_og_timber_only_animates')

    test281_empty(bid)
    for (var i = 0; i < 8; i++) {
        b = city.get_building(bid)
        b.num_workers = b.max_workers
        b.play_animation = true
        __test_pump_frames(120)
        if (!city.get_building(bid).play_animation) {
            break
        }
    }
    if (city.get_building(bid).play_animation) {
        return test281_fail('day tick left play_animation=true without timber')
    }
    __log_marker('test281_day_tick_stops_without_materials')

    game_features.set('gameplay_chariots_workshop_needs_weapons', true)
    var bid2 = test281_place()
    if (!bid2) {
        return
    }
    if (city.get_building(bid2).second_material != 'weapons') {
        return test281_fail('feature on: second input=' + city.get_building(bid2).second_material)
    }
    test281_animates(bid)
    if (city.get_building(bid).second_material != 'weapons') {
        return test281_fail('feature on: existing workshop second input=' + city.get_building(bid).second_material)
    }
    city.get_building(bid2).consume_resource(RESOURCE_TIMBER, -100)
    if (test281_animates(bid2)) {
        return test281_fail('feature on: animates with timber but no weapons')
    }
    city.get_building(bid2).consume_resource(RESOURCE_WEAPONS, -100)
    if (!test281_animates(bid2)) {
        return test281_fail('feature on: stopped with timber+weapons')
    }
    __log_marker('test281_feature_needs_weapons')

    game_features.set('gameplay_chariots_workshop_needs_weapons', __test281_feat_prev)
    __test281_ok = true
    __test_signal_ready()
}

function check_valid() {
    return __test281_ok
        && __test_find_inlog('[test-marker] test281_og_footprint_and_inputs')
        && __test_find_inlog('[test-marker] test281_city_sound_channel')
        && __test_find_inlog('[test-marker] test281_og_timber_only_animates')
        && __test_find_inlog('[test-marker] test281_day_tick_stops_without_materials')
        && __test_find_inlog('[test-marker] test281_feature_needs_weapons')
}
