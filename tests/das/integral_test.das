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

function set_feature(name : string; value : bool) {
    game_feature_set(name, value)
    if (game_feature_get_bool(name) != value) {
        panic("the feature {name} is not set")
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
}

function start_foreign_army_invasion(army : ForeignArmy) : int {
    return call_record_native("city_start_foreign_army_invasion", army)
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

function test_prepare_terrain_patch(center : int2; size, mask : int) {
    let corner = center - int2(size / 2)
    for (y in range(corner.y, corner.y + size)) {
        for (x in range(corner.x, corner.x + size)) {
            map_terrain_add(int2(x, y), mask)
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

function with_info_window(id : int; look : block<() : void>) {
    test_show_tile_info(id)
    test_pump_frames(5)
    invoke(look)
    window_go_back()
    test_pump_frames(2)
}

function check_building_placed(id : int; kind : BuildingType) : bool {
    if (!check(id != 0, "{kind} is placed")) {
        return false
    }
    let same_type = check_equal(building_type(id), int(kind), "the type of the building {id}")
    let tile = building_tile(id)
    return check_equal(building_at(tile.x, tile.y), id, "the building on the tile of {id}") && same_type
}
