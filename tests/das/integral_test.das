module integral_test shared public

require engine_natives public
require engine_test_natives public
require game_calls public
require tests/test_events public

let DEFAULT_MAP = "data/default.map"

function check(ok : bool; what : string) : bool {
    return ok ? pass_check() : fail_check(what)
}

function check_equal(got : int8 | uint8 | int16 | uint16; want : int; what : string) : bool {
    return check_equal(int(got), want, what)
}

function check_equal(got, want; what : string) : bool {
    return got == want ? pass_check() : fail_check("{what}: got {got}, want {want}")
}

function check_not_equal(got, unwanted; what : string) : bool {
    return got != unwanted ? pass_check() : fail_check("{what}: got {got}")
}

function check_near(got, want, tolerance : float; what : string) : bool {
    return abs(got - want) <= tolerance ? pass_check() : fail_check("{what}: got {got}, want {want} +- {tolerance}")
}

function check_log(text : string) : bool {
    return test_find_inlog(text) ? pass_check() : fail_check("not in the log: {text}")
}

function check_no_log(text : string) : bool {
    return test_find_inlog(text) ? fail_check("in the log: {text}") : pass_check()
}

function wait_until(max_frames : int; ready : block<() : bool>) : bool {
    for (_ in range(max_frames)) {
        if (invoke(ready)) {
            return true
        }
        test_pump_frames(1)
    }
    return invoke(ready)
}

function save_and_load(name : string) {
    check(test_save_memory(name), "the city is saved")
    check(test_load_memory(name), "the city is loaded")
    test_drop_memory_save(name)
}

function set_feature(name : string; value : bool) {
    game_feature_set(name, value)
    if (game_feature_get_bool(name) != value) {
        panic("the feature {name} is not set")
    }
}

function test_features_default() {
    for (index in range(game_features_count())) {
        let name = game_feature_name(index)
        let is_switch = game_feature_type_name(game_feature_type(name)) == "setting_bool" && !empty(game_feature_text(name))
        if (is_switch && game_feature_get_bool(name) != game_feature_default_bool(name)) {
            game_feature_set(name, game_feature_default_bool(name))
        }
    }
}

function set_building_property(id : int; name : string; value) {
    if (!test_building_set_property(id, name, value)) {
        panic("the building {id} has no property {name}")
    }
}

function set_building_properties(id : int; values : table<string; int>) {
    for (name, value in keys(values), values(values)) {
        set_building_property(id, name, value)
    }
}

struct ForeignArmy {
    mode : AttackFaction = AttackFaction.enemies
    enemy : EnemyType = EnemyType.barbarian
    size : int
    tilex : int = -1
    tiley : int = -1
    invasion_id : int
    want_destroy_buildings : int
    invasion_attack_target : EventAttack = EventAttack.random
    on_completed_tag : int
    via_sea : int
    sea_point : int = -1
    warships : int
    invader : int
    spawn_kind : int = -1
}

function start_foreign_army_invasion(army : ForeignArmy) : int {
    return call_record_native("city_start_foreign_army_invasion", army)
}

struct CityProblem {
    health : int
    food_supply_months : int
    invasion_running : bool
    has_defenders : bool
    favour_army_sent : bool
    workers_allocated : int
    workers_needed : int
    lowest_god_mood : int
    kingdom_rating : int
    population : int
    workers_unemployed : int
    average_entertainment : int
}

let CALM_CITY = CityProblem(health = 100, food_supply_months = 12, lowest_god_mood = 100, kingdom_rating = 100,
    average_entertainment = 100)
let CRISIS_CITY = CityProblem(health = 15, invasion_running = true, workers_allocated = 70, workers_needed = 100,
    lowest_god_mood = 25, population = 1000)
let DEFENDED_CITY = CityProblem(health = 50, food_supply_months = 1, invasion_running = true, has_defenders = true,
    workers_allocated = 100, workers_needed = 100, lowest_god_mood = 50, kingdom_rating = 50, population = 100,
    workers_unemployed = 20, average_entertainment = 50)

function set_city_problem(problem : CityProblem) {
    call_record_native("test_city_problem_load", problem)
}

function set_advisor_state(values : table<string; int>) {
    for (name, value in keys(values), values(values)) {
        test_advisor_state_set(name, value)
    }
}

function set_advised_city(changed : table<string; int>) : string {
    test_advisor_state_clear()
    set_advisor_state({ "sentiment" => 60, "low_mood_cause" => 0, "migration_direction" => 0, "kingdom_soldiers" => 0,
        "enemies" => 0, "soldiers" => 0, "newcomers" => 0, "refused_immigrants_today" => 0, "room_in_houses" => 10,
        "migration_percentage" => 100, "no_immigration_cause" => 0, "unemployment_percentage" => 0,
        "workers_needed" => 0, "kingdom_supplies_grain" => 0, "food_supply_months" => 3, "food_stored_total" => 300,
        "food_needed_per_month" => 100, "population" => 100, "food_supply_percentage" => 100, "health" => 50,
        "god_mood0" => 50, "god_mood1" => 50, "god_mood2" => 50, "god_mood3" => 50, "god_mood4" => 50,
        "taxes_collected" => 0, "taxes_uncollected" => 0, "treasury" => 1000, "balance_last_year" => 1000,
        "crimes_this_month" => 0, "gold_stolen_this_month" => 0, "invasion_running" => 0, "troops_requested" => 0,
        "troops_away" => 0, "requests_waiting" => 0, "flood_quality" => 50, "flood_month" => 2 })
    set_advisor_state(changed)
    var city_name = "a city"
    for (name, value in keys(changed), values(changed)) {
        city_name = "{city_name}, {name} {value}"
    }
    return city_name
}

function clear_win_criteria() {
    set_win_criteria_population_enabled(0)
    set_win_criteria_culture_enabled(0)
    set_win_criteria_prosperity_enabled(0)
    set_win_criteria_monuments_enabled(0)
    set_win_criteria_kingdom_enabled(0)
    set_win_criteria_housing_count_enabled(0)
    set_win_criteria_housing_level_enabled(0)
    set_win_criteria_time_limit_enabled(0)
    set_win_criteria_survival_time_enabled(0)
    city_victory_clear_goals()
}

function set_difficulty(level : int) {
    for (_ in range(5)) {
        game_decrease_difficulty()
    }
    for (_ in range(level)) {
        game_increase_difficulty()
    }
}

function test_ensure_city_session(map_path : string = DEFAULT_MAP) {
    if (!game_session_active() && !test_start_city_session(map_path)) {
        panic("no city on {map_path}")
    }
}

function test_reload_city_session(map_path : string = DEFAULT_MAP) {
    test_end_city_session()
    test_ensure_city_session(map_path)
}

function map_center() : int2 {
    return map_size() / 2
}

function allow_building(kind : BuildingType) {
    if (!scenario_building_allowed(int(kind))) {
        scenario_building_allow(int(kind), true)
    }
}

function create_building(kind : BuildingType; tile : int2 = int2(-1)) : int {
    let id = test_building_create(kind, tile.x, tile.y)
    check(id != 0, "{kind} is created")
    return id
}

function create_house(kind : BuildingType; tile : int2; people : int) : int {
    let id = create_building(BuildingType.house_crude_hut, tile)
    check(test_house_change_to(id, kind) != 0, "the hut becomes {kind}")
    test_house_set_population(id, people)
    return id
}

function create_figure(kind : FigureType; tile : int2 = int2(-1)) : int {
    let id = test_figure_create(kind, tile.x, tile.y)
    check(id != 0, "{kind} is created")
    return id
}

function is_alive(id : int) : bool {
    return test_figure_is_alive(id) == 1
}

function figures_of(kind : FigureType) : array<int> {
    var ids : array<int>
    for (id in range(1, MAX_FIGURES)) {
        if (figure_get_type(id) == int(kind) && is_alive(id)) {
            ids.push(id)
        }
    }
    return <- ids
}

function test_planner_enter_build_mode(kind : BuildingType) : bool {
    allow_building(kind)
    emit(event_city_building_mode(value = int(kind)))
    test_process_events()
    return city_planner_build_type() == kind
}

function test_planner_exit_build_mode() {
    if (city_planner_in_progress()) {
        city_planner_construction_cancel()
    }
    emit(event_city_building_mode(value = int(BuildingType.none)))
    test_process_events()
}

function planner_accepts(tile : int2) : bool {
    city_planner_update(tile.x, tile.y)
    return city_planner_can_be_placed() == CAN_PLACE
}

function test_placement(kind : BuildingType; tile : int2) : int {
    if (!check(test_planner_enter_build_mode(kind), "the build mode of {kind}")) {
        return -1
    }
    city_planner_update(tile.x, tile.y)
    let placement = city_planner_can_be_placed()
    test_planner_exit_build_mode()
    return placement
}

struct TileSearch {
    footprint : int
    step : int
    size : int2
    center : int2
    best : int2 = int2(-1)
    best_distance : int

    function distance(tile : int2) : int {
        let d = tile - self.center
        return d.x * d.x + d.y * d.y
    }

    function is_better(tile : int2) : bool {
        let far = self.distance(tile)
        return (self.best.x < 0 || far < self.best_distance
            || far == self.best_distance && (tile.y < self.best.y || tile.y == self.best.y && tile.x < self.best.x))
    }

    function in_map(tile : int2) : bool {
        return (tile.x >= self.footprint && tile.x < self.size.x - self.footprint && tile.y >= self.footprint
            && tile.y < self.size.y - self.footprint)
    }

    function try_tile(x, y : int) {
        let tile = int2(x, y)
        if (x % self.step == 0 && y % self.step == 0 && self.in_map(tile) && self.is_better(tile) && planner_accepts(tile)) {
            self.best = tile
            self.best_distance = self.distance(tile)
        }
    }

    function run() {
        let farthest = max(self.size.x - self.center.x, self.size.y - self.center.y)
        for (radius in range(farthest + 1)) {
            if (self.best.x >= 0 && radius * radius > self.best_distance) {
                break
            }
            let low = self.center - int2(radius)
            let high = self.center + int2(radius)
            for (y in range(low.y, high.y + 1)) {
                if (y == low.y || y == high.y) {
                    for (x in range(low.x, high.x + 1)) {
                        self.try_tile(x, y)
                    }
                } else {
                    self.try_tile(low.x, y)
                    self.try_tile(high.x, y)
                }
            }
        }
    }
}

function test_find_buildable_tile(kind : BuildingType; step : int = 1) : int2 {
    if (!test_planner_enter_build_mode(kind)) {
        return int2(-1)
    }
    var search = TileSearch(footprint = building_static_building_size(kind), step = step, size = map_size(), center = map_center())
    search.run()
    test_planner_exit_build_mode()
    return search.best
}

function construct_row_tiles(kind : BuildingType; step, columns, count : int) : array<int2> {
    var tiles : array<int2>
    let start = test_find_buildable_tile(kind)
    if (start.x >= 0 && test_planner_enter_build_mode(kind)) {
        for (i in range(columns * columns)) {
            let tile = start + step * int2(i % columns, i / columns)
            if (length(tiles) < count && planner_accepts(tile)) {
                tiles.push(tile)
            }
        }
        test_planner_exit_build_mode()
    }
    check_equal(length(tiles), count, "free tiles for a row of {kind}")
    return <- tiles
}

function construct(from, to : int2) : int {
    city_planner_construction_start(from.x, from.y)
    city_planner_construction_update(to.x, to.y)
    city_planner_construction_finalize()
    let id = city_planner_last_created_building_id()
    city_planner_validate_last_created()
    return id
}

function construct_at(kind : BuildingType; tile : int2) : int {
    let id = construct(tile, tile)
    return id != 0 && building_type(id) == int(kind) ? id : 0
}

function test_building_place(kind : BuildingType; tile : int2) : int {
    if (!test_planner_enter_build_mode(kind)) {
        test_planner_exit_build_mode()
        return 0
    }
    let id = planner_accepts(tile) ? construct_at(kind, tile) : 0
    test_planner_exit_build_mode()
    return id
}

function test_building_place(kind : BuildingType) : int {
    let tile = test_find_buildable_tile(kind)
    return tile.x < 0 ? 0 : test_building_place(kind, tile)
}

function place_road(from, to : int2) {
    check(test_planner_enter_build_mode(BuildingType.road), "the road mode")
    city_planner_update(to.x, to.y)
    construct(from, to)
    test_planner_exit_build_mode()
    test_update_road_network()
    for (tile in fixed_array(from, to)) {
        check(test_tile_road_network(test_grid_offset_xy(tile.x, tile.y)) > 0, "a road network at {tile}")
    }
}

function test_prepare_terrain_patch(center : int2; size, mask : int) {
    let corner = center - int2(size / 2)
    for (y in range(corner.y, corner.y + size)) {
        for (x in range(corner.x, corner.x + size)) {
            map_terrain_add(int2(x, y), mask)
        }
    }
}

function paint_roads(origin : int2; rows) {
    for (row, y in rows, count()) {
        for (x in range(length(row))) {
            if (character_at(row, x) == '#') {
                map_terrain_add(origin + int2(x, y), TERRAIN_ROAD)
            }
        }
    }
}

function test_farm_place(kind : BuildingType; mask : int) : int {
    let footprint = building_static_building_size(kind)
    test_prepare_terrain_patch(map_center(), footprint + 2, mask)
    return test_building_place(kind, map_center() - int2(footprint / 2))
}

function test_prepare_shoreline_patch(center : int2; water_width, water_height : int) {
    let left = center.x - water_width / 2
    for (y in range(center.y, center.y + water_height)) {
        for (x in range(left, left + water_width)) {
            map_tiles_set_water(int2(x, y))
        }
    }
    let entry = int2(center.x, center.y + water_height / 2)
    test_set_scenario_river_points(entry.x, entry.y, entry.x, entry.y)
    map_water_cache_river_tiles()
    map_water_rebuild_shores()
    test_map_routing_update_water()
}

function test_shoreline_building_place(kind : BuildingType; building_size : int) : int {
    let center = map_center()
    let wide = building_size >= 3
    test_prepare_shoreline_patch(center, building_size + (wide ? 4 : 2), wide ? 3 : 2)
    if (!test_planner_enter_build_mode(kind)) {
        test_planner_exit_build_mode()
        return 0
    }

    var id = 0
    let offsets = fixed_array(int2(-1, -1), int2(-2, -1), int2(-1, -2))
    for (offset, i in offsets, count()) {
        if (id == 0 && (wide || i == 0) && planner_accepts(center + offset)) {
            id = construct_at(kind, center + offset)
        }
    }
    test_planner_exit_build_mode()
    return id
}

function show_advisor(advisor : Advisor) {
    ui_window_city_show()
    city_set_advisor_available(int(advisor), 1)
    emit(event_show_advisor(advisor = int(advisor)))
    test_pump_frames(3)
}

function send_window_event(window, event : string; value : int = 0) {
    check(test_window_event(window, event, value), "{window} takes {event}")
    test_pump_frames(3)
}

function send_window_event(window, event, text : string) {
    check(test_window_text_event(window, event, text), "{window} takes {event}")
    test_pump_frames(3)
}

function check_window_opened(window : string) {
    test_pump_frames(10)
    check_log("[test-marker] window_show:{window}")
    window_go_back()
    test_pump_frames(2)
}

function with_info_window(id : int; look : block<() : void>) {
    test_show_tile_info(id)
    test_pump_frames(5)
    invoke(look)
    window_go_back()
    test_pump_frames(2)
}

function check_info_advisors(advisor : Advisor) {
    check_equal(object_info_go_to_advisor_first(), advisor, "the first advisor of the window")
    check_equal(object_info_go_to_advisor_left_a(), Advisor.none, "the second advisor of the window")
    check_equal(object_info_go_to_advisor_left_b(), Advisor.none, "the third advisor of the window")
    check_equal(test_info_ui_enabled("first_advisor"), 1, "the button of the first advisor")
    check_equal(test_info_ui_enabled("second_advisor"), 0, "the button of the second advisor")
    check_equal(test_info_ui_enabled("third_advisor"), 0, "the button of the third advisor")
}

function roll_trader_batch(kind : FigureType; so_far : int2) : int2 {
    var rolled = so_far
    for (_ in range(50)) {
        let capacity = test_trader_capacity(test_figure_create(kind, -1, -1))
        if (capacity >= 0) {
            rolled = int2(min(rolled.x, capacity), max(rolled.y, capacity))
        }
    }
    city_remove_figures(int(kind))
    return rolled
}

function roll_trader_capacity(kind : FigureType; batches, enough : int) : int2 {
    var rolled = int2(INT_MAX, 0)
    for (_ in range(batches)) {
        if (rolled.y < enough) {
            rolled = roll_trader_batch(kind, rolled)
        }
    }
    return rolled
}

function find_trade_city(resource : Resource) : int {
    for (id in range(1, 80)) {
        if (test_empire_city_trade_only(id, resource, 1500) >= 0) {
            return id
        }
    }
    panic("no city that trades")
    return 0
}

function monument_slots() : int3 {
    return int3(scenario_monuments_first(), scenario_monuments_second(), scenario_monuments_third())
}

function set_monument_slots(ids : int3) {
    set_scenario_monuments_first(ids.x)
    set_scenario_monuments_second(ids.y)
    set_scenario_monuments_third(ids.z)
}

function test_monument_slots(kinds : array<BuildingType>) {
    var ids : int3
    for (kind, slot in kinds, range(3)) {
        ids[slot] = monument_goal_id(kind)
    }
    set_monument_slots(ids)
}

function check_building_placed(id : int; kind : BuildingType) : bool {
    if (!check(id != 0, "{kind} is placed")) {
        return false
    }
    let same_type = check_equal(building_type(id), int(kind), "the type of the building {id}")
    let tile = building_tile(id)
    return check_equal(building_at(tile.x, tile.y), id, "the building on the tile of {id}") && same_type
}

function add_goods(id : int; goods : Resource; amount : int) {
    building_at(id).consume_resource(goods, -amount)
}

function check_by_difficulty(kind : BuildingType; field : string; want : int[5]) {
    for (value, difficulty in want, count()) {
        check_equal(test_building_dcy(kind, field, difficulty), value, "{field} of {kind} at difficulty {difficulty}")
    }
}

function connect_store(id : int) : int {
    let tile = building_tile(id)
    for (x in range(-1, building_at(id).size + 1)) {
        map_terrain_add(tile + int2(x, -1), TERRAIN_ROAD)
    }
    test_update_road_network()
    building_at(id).has_road_access = true
    return test_tile_road_network(test_grid_offset_xy(tile.x, tile.y - 1))
}
