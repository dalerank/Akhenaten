module industry shared public

require tests/land public

let STAFF = 12
let DONE = 400
let LOAD = 100

function check_by_difficulty(kind : BuildingType; field : string; want : int[5]) {
    for (value, difficulty in want, count()) {
        check_equal(test_building_dcy(kind, field, difficulty), value, "{field} of {kind} at difficulty {difficulty}")
    }
}

function place_checked(kind : BuildingType; tile : int2 = int2(-1)) : int {
    let id = tile.x < 0 ? test_building_place(kind) : test_building_place(kind, tile)
    check_building_placed(id, kind)
    return id
}

function add_goods(id : int; goods : Resource; amount : int) {
    building_at(id).consume_resource(goods, -amount)
}

function staff_building(id, workers : int) {
    test_building_force_road_access(id)
    test_building_set_houses_covered(id, 100)
    test_building_set_workers(id, workers)
    test_building_update_day(id)
}

function make_days(id, days : int) {
    for (_ in range(days)) {
        test_city_industry_update_production()
        test_building_update_day(id)
    }
}

function animates(id : int) : bool {
    building_at(id).play_animation = true
    test_building_call(id, "update_animation")
    return building_at(id).play_animation
}

function check_animation_needs(kind : BuildingType; materials : array<Resource>) : int {
    start_city()
    let id = place_checked(kind)
    test_building_set_workers(id, 20)
    check(!animates(id), "{kind} stands without materials")
    for (material in materials) {
        add_goods(id, material, LOAD)
    }
    check(animates(id), "{kind} works with {materials}")
    return id
}

function check_day_stops_animation(id : int) {
    building_at(id).play_animation = true
    for (_ in range(8)) {
        building_at(id).num_workers = building_at(id).max_workers
        if (building_at(id).play_animation) {
            test_pump_frames(120)
        }
    }
    check(!building_at(id).play_animation, "a day without materials stops the animation")
}

struct Workshop {
    id : int
    materials : array<Resource>
    product : Resource

    function fill(amount : int) {
        for (material in self.materials) {
            add_goods(self.id, material, amount)
        }
    }

    function check_state(progress, stock : int; what : string) {
        check_equal(building_industry_progress(self.id), progress, "progress {what}")
        for (material in self.materials) {
            check_equal(building_at(self.id).stored_resource(material), stock, "{material} {what}")
        }
        check_equal(building_at(self.id).stored_resource(self.product), 0, "{self.product} {what}")
    }

    function check_cart() {
        test_building_spawn_figure(self.id)
        let cart = test_building_figure_id(self.id, int(BuildingSlot.cartpusher))
        if (check(cart != 0 && figure_is_valid(cart), "a cart leaves")) {
            check_equal(test_figure_resource(cart), int(self.product), "the load of the cart")
            check_equal(test_figure_carrying_amount(cart), LOAD, "the amount on the cart")
        }
    }

    function check_cycle() {
        test_building_update_day(self.id)
        self.check_state(0, LOAD, "before the first day")
        test_city_industry_update_production()
        self.check_state(STAFF, LOAD, "after a day")
        make_days(self.id, 40)
        self.check_state(DONE, LOAD, "when it is done")
        check_equal(building_industry_progress_pct(self.id), 100, "percent when it is done")
        self.check_cart()
        self.check_state(0, 0, "after the cart")
    }
}

function add_rocks(site : int2; terrain : int = TERRAIN_ROCK) {
    map_terrain_add(site + int2(2, 0), terrain)
    map_terrain_add(site + int2(2, 1), terrain)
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

function plant_tree(yard, growth : int) : int2 {
    let road = building_tile(yard) + int2(2, 0)
    let tree = road + int2(2, 0)
    map_terrain_add(road, TERRAIN_ROAD)
    map_terrain_add(road + int2(1, 0), TERRAIN_ROAD)
    map_terrain_add(tree, TERRAIN_TREE)
    test_map_set_vegetation_growth(tree.x, tree.y, growth)
    test_building_set_road_access(yard, road.x, road.y)
    test_map_routing_update_land()
    return tree
}

function send_lumberjacks(yard : int) : int {
    city_remove_figures(int(FigureType.lumberjack))
    test_building_set_figure_spawn_delay(yard, 50)
    test_building_call(yard, "spawn_figure")
    return building_at(yard).figures_count(FigureType.lumberjack)
}
