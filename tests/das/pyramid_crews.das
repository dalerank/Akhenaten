module pyramid_crews shared public

require tests/monuments public

enum Bricklayer {
    roam
    go_to_site
    work
    return_home
    climb_ramp
    find_part
    go_to_guild_road
    walk_to_part
    wait_for_block
}

enum Laborer {
    idle = 8
    going_out = 9
    to_yard = 15
    at_yard = 16
    to_pyramid = 17
    climb_ramp = 18
    delivered = 29
    sled_at_ramp = 30
    sled_to_tomb = 36
    sled_to_mastaba = 37
    sled_return = 38
}

enum Sled {
    follow = 8
    dropped = 9
}

let MUDBRICK = BuildingType.small_mudbrick_pyramid
let CREW_SITE = int2(66)
let LOAD = 400
let TRAIN = 6
let LONGEST_WAY = 6000
let FERRY_WAITING = 4
let CLAY_DELIVERY = "gameplay_change_mastaba_clay_delivery"

function check_action(id : int; action; what : string) : bool {
    return check_equal(test_figure_get_action(id), int(action), "the action {what}")
}

function in_action(id : int; action) : bool {
    return test_figure_get_action(id) == int(action)
}

function ticks_until(limit : int; done : block<() : bool>) : int {
    for (tick in range(limit)) {
        test_figures_update()
        if (invoke(done)) {
            return tick + 1
        }
    }
    return -1
}

function place_staffed(kind : BuildingType; tile : int2) : int {
    let id = test_building_place(kind, tile)
    check_building_placed(id, kind)
    test_building_set_workers(id, int(building_at(id).max_workers))
    return id
}

function create_laborer(home : int; tile : int2) : int {
    let laborer = create_figure(FigureType.laborer, tile)
    test_figure_set_home_slot(laborer, home)
    return laborer
}

function check_carries(id : int; resource : Resource) {
    check_equal(test_figure_resource(id), int(resource), "the goods of the figure {id}, {resource}")
}

function lives(id : int) : bool {
    return figure_at(id) != null
}

function goods_in(building : int; resource : Resource) : int {
    return building_at(building).stored_resource(resource)
}

struct Crew {
    pyramid : int
    tile : int2
    trade : FigureType
    material : Resource
    guild : int
    mason : int
    camp : int
    yard : int
    laborer : int

    function hire() {
        let masons = self.trade == FigureType.stonemason
        self.guild = place_staffed(masons ? BuildingType.stonemasons_guild : BuildingType.bricklayers_guild,
            self.tile + int2(18, 0))
        self.mason = create_figure(self.trade, self.tile + int2(0, 3))
        test_figure_set_home_slot(self.mason, self.guild)
        building_at(self.pyramid).add_workers(*figure_at(self.mason))
        if (masons) {
            check(test_pyramid_park_waiting_mason(self.pyramid, self.mason) != 0, "the stonemason waits for a block")
        } else {
            check(pyramid_claim_bricklayer_task(self.mason) != 0, "the bricklayer gets a part")
            test_figure_set_action(self.mason, int(Bricklayer.wait_for_block))
        }
    }

    function open_yard(amount : int) {
        self.camp = place_staffed(BuildingType.work_camp, self.tile + int2(16, 0))
        self.yard = stock_yard(self.material, amount, self.tile + int2(12, 4))
        building_at(self.yard).has_road_access = true
    }

    function send_laborer(from : int2) {
        self.laborer = create_laborer(self.camp, from)
        building_at(self.pyramid).add_workers(*figure_at(self.laborer))
        figure_at(self.laborer).assign_brick_delivery(*building_at(self.pyramid), self.mason)
    }

    function place_block() {
        let blocks = pyramid_remaining_blocks(self.pyramid)
        pyramid_laborer_wake_mason(self.mason)
        test_figure_set_wait_ticks(self.mason, 200)
        check(ticks_until(20) { return pyramid_remaining_blocks(self.pyramid) < blocks; } > 0, "the block is laid")
        check_equal(pyramid_remaining_blocks(self.pyramid), blocks - 1, "the blocks after the first one")
    }
}

function start_crew(kind : BuildingType; tile : int2 = CREW_SITE) : Crew {
    let brick = kind == MUDBRICK || kind == BuildingType.small_mastaba
    let stone = kind == BuildingType.small_stepped_pyramid ? Resource.stone : Resource.limestone
    start_monument_city()
    return Crew(pyramid = place_in_block_phase(kind, tile), tile = tile,
        trade = brick ? FigureType.bricklayer : FigureType.stonemason, material = brick ? Resource.bricks : stone)
}

function check_first_block(kind : BuildingType; tile : int2; blocks : int; paired : bool) {
    var crew = start_crew(kind, tile)
    check_equal(pyramid_remaining_blocks(crew.pyramid), blocks, "the blocks of {kind}")
    crew.hire()
    test_figures_update()
    if (paired) {
        test_pyramid_park_waiting_mason(crew.pyramid, crew.mason)
    }
    check_equal(monument_waiting_mason(*building_at(crew.pyramid)), crew.mason, "the bricklayer that waits")
    crew.place_block()
}

function sled_train(laborer : int) : array<int> {
    return <- [for (position in range(1, TRAIN + 1)); pyramid_train_member(laborer, position)]
}

function last_sled(laborer : int) : int {
    return pyramid_train_member(laborer, TRAIN)
}

function count_followers(laborer : int) : int {
    var followers = 0
    for (member in sled_train(laborer)) {
        followers += member != 0 && in_action(member, Sled.follow) ? 1 : 0
    }
    return followers
}

function check_train(laborer : int; what : string) {
    check_equal(count_followers(laborer), TRAIN, "the sled train {what}")
}

function count_sleds() : int {
    return test_count_figures(FigureType.sled) + test_count_figures(FigureType.sled_puller)
}

function check_no_sleds(what : string) {
    check_equal(count_sleds(), 0, "the sleds and pullers {what}")
}

function load_sled(laborer, building : int; resource : Resource) {
    test_figure_set_collecting_item(laborer, int(resource))
    test_figure_set_action(laborer, int(Laborer.to_pyramid))
    check_equal(pyramid_spawn_sled_train(laborer, building), TRAIN, "a sled and its pullers")
}

function act(figures : array<int>) {
    for (id in figures) {
        test_figure_action_perform(id)
    }
}

function start_delivery(kind : BuildingType) : Crew {
    var crew = start_crew(kind)
    crew.hire()
    check_equal(worker_block_material_for(crew.pyramid, crew.mason), int(crew.material), "the material of {kind}")
    crew.open_yard(LOAD)
    crew.send_laborer(building_tile(crew.yard))
    check_action(crew.laborer, Laborer.to_yard, "after the order for a block")
    check_no_sleds("before the load is taken")
    return crew
}

function wait_for_train(crew : Crew) {
    check(ticks_until(120) { return count_followers(crew.laborer) == TRAIN; } > 0, "a sled train after the loading")
    check_equal(goods_in(crew.yard, crew.material), 0, "the goods left in the yard")
    check_carries(last_sled(crew.laborer), crew.material)
}

function wait_for_delivery(laborer : int) {
    let ticks = ticks_until(LONGEST_WAY) {
        return !lives(laborer) || in_action(laborer, Laborer.delivered)
    }
    check(ticks > 0 && lives(laborer), "the laborer delivers the load")
}

struct ClayHaul {
    mastaba : int
    camp : int
    yard : int
    laborer : int

    function send() {
        self.laborer = create_laborer(self.camp, building_tile(self.yard))
        worker_find_work(self.laborer)
    }

    function haul() {
        self.send()
        check_action(self.laborer, Laborer.to_yard, "of a laborer that needs clay")
        let ticks = ticks_until(200) {
            return in_action(self.laborer, Laborer.sled_to_mastaba) && count_followers(self.laborer) == TRAIN
        }
        check(ticks > 0, "a sled train with clay")
    }
}

function start_clay_haul(road : bool) : ClayHaul {
    start_monument_city()
    var haul = ClayHaul(mastaba = place_monument(BuildingType.small_mastaba, CREW_SITE, 10))
    haul.camp = place_staffed(BuildingType.work_camp, CREW_SITE + int2(16, 0))
    if (road) {
        place_road(CREW_SITE + int2(12, 3), CREW_SITE + int2(14, 3))
    }
    haul.yard = stock_yard(Resource.clay, 2 * LOAD, CREW_SITE + int2(12, 0))
    if (road) {
        test_check_kingdome_access()
        check(test_building_road_access_tile(haul.yard) >= 0, "the road to the yard")
    } else {
        building_at(haul.yard).has_road_access = true
    }
    test_monument_set_phase(haul.mastaba, 3)
    return haul
}

struct FerryRide {
    landing : int
    boat : int
    laborer : int

    function board() {
        check(test_ferry_landing_enqueue(self.landing, self.laborer) != 0, "the laborer waits for the ferry")
    }

    function sail() {
        check_equal(test_ferry_boat_load(self.boat, self.landing), 1, "the passengers of the ferry")
    }

    function land() {
        test_ferry_boat_unload(self.boat, self.landing)
    }
}

function place_landing(tile : int2) : int {
    return planner_accepts(tile) ? construct_at(BuildingType.ferry, tile) : 0
}

function start_ferry_ride() : FerryRide {
    start_monument_city()
    test_prepare_shoreline_patch(map_center(), 5, 5)
    check(test_planner_enter_build_mode(BuildingType.ferry), "the ferry mode")
    let landing = place_landing(map_center() - int2(1))
    let opposite = place_landing(map_center() + int2(-1, 4))
    test_planner_exit_build_mode()
    if (!check(landing != 0 && opposite != 0, "both landings of the ferry")) {
        panic("no ferry to test")
    }
    test_building_set_workers(landing, 8)
    let boat = create_figure(FigureType.ferry_boat, building_tile(landing))
    test_figure_set_home(boat, landing)
    test_building_set_figure_slot(landing, int(BuildingSlot.boat), boat)
    test_figure_set_action(boat, FERRY_WAITING)
    return FerryRide(landing = landing, boat = boat, laborer = create_figure(FigureType.laborer, map_center() + int2(8)))
}

function check_aboard(laborer : int; aboard : bool; what : string) {
    var train <- sled_train(laborer)
    act(train)
    check_train(laborer, what)
    for (member, i in train, count(1)) {
        check_equal(test_figure_is_visible(member) != 0, !aboard, "the member {i} of the sled train is seen {what}")
    }
}
