require tests/events

// OG city/locusts.c, scenario_events.c:208-217, laborer.c:1231,1473: the event takes 15 happiness and the locusts come two
// months before the flood, 9 for each farm, for 2632 ticks. The farm loses its workers, the crop is at most the ticks that
// are left minus 1000, at 1000 ticks they fly off, and laborers pass by farms until the plague is over.

let SAVE = "test_locusts.svx"
let LOCUST = FigureType.locust
let FARM = BuildingType.grain_farm
let WAITS_FOR_FLOOD = -1
let PLAGUE_TICKS = 2632
let FLY_OFF_TICKS = 1000
let LOCUSTS_PER_FARM = 9

enum LocustAction {
    eating = 122
    flying_off = 123
}

function plague_month() : int {
    let before_flood = (test_floods_season_month() + 11) % 12
    return before_flood > 2 ? before_flood - 2 : before_flood + 10
}

function start_farm_city() : int {
    test_reload_city_session()
    allow_building(FARM)
    test_set_treasury(500000)
    city_remove_figures(int(LOCUST))
    let farm = test_farm_place(FARM, TERRAIN_FLOODPLAIN)
    check_building_placed(farm, FARM)
    return farm
}

function locusts_of(farm : int) : array<int> {
    var locusts : array<int>
    for (id in figures_of(LOCUST)) {
        if (test_locust_farm(id) == farm) {
            locusts.push(id)
        }
    }
    return <- locusts
}

function check_waits(when : string) {
    check_equal(test_plagues_locusts_countdown(), WAITS_FOR_FLOOD, "the plague {when}")
    check_equal(test_count_figures(LOCUST), 0, "locusts {when}")
}

function check_event() {
    let house = create_building(BuildingType.house_crude_hut)
    test_house_set_population(house, 10)
    test_house_set_happiness(house, 50)
    fire_event(ChainEvent(kind = EventType.locusts, amount = 1))
    check_waits("after the event")
    check_equal(test_house_happiness(house), 35, "the happiness after the event")
    test_plagues_tick(100)
    test_locust_update_month(plague_month() % 12 + 1)
    check_waits("in another month")
}

function check_plague(farm : int) {
    test_building_set_workers(farm, 5)
    building_farm_set_progress(farm, 2000)
    test_locust_update_month(plague_month())
    check_equal(test_plagues_locusts_countdown(), PLAGUE_TICKS, "the ticks of the plague")
    let locusts = test_count_figures(LOCUST)
    check(locusts >= LOCUSTS_PER_FARM && locusts % LOCUSTS_PER_FARM == 0, "{locusts} locusts")
    check_equal(length(locusts_of(farm)), LOCUSTS_PER_FARM, "locusts of the farm")
    check_equal(int(building_at(farm).num_workers), 0, "workers of the farm")
}

function check_eating(farm : int) {
    let locust = locusts_of(farm)[0]
    test_figure_set_action(locust, int(LocustAction.eating))
    test_figure_action_perform(locust)
    check_equal(building_farm_progress(farm), PLAGUE_TICKS - FLY_OFF_TICKS, "the crop that is left")
    check_equal(figure_get_action_state(locust), int(LocustAction.eating), "the locust eats on")

    test_plagues_set_locusts_countdown(FLY_OFF_TICKS)
    test_figure_action_perform(locust)
    check_equal(building_farm_progress(farm), 0, "the crop when the locusts fly off")
    check_equal(figure_get_action_state(locust), int(LocustAction.flying_off), "the locust flies off")
    test_plagues_tick(10)
    check_equal(test_plagues_locusts_countdown(), FLY_OFF_TICKS - 10, "the ticks of the plague 10 ticks later")
}

function find_work(camp : int; tile : int2) : int {
    let laborer = create_figure(FigureType.laborer, tile)
    test_figure_set_home_slot(laborer, camp)
    return worker_find_work(laborer)
}

function check_laborers() {
    let farm = start_farm_city()
    let center = map_center()
    set_city_floods_state(FloodState.farmable)
    allow_building(BuildingType.work_camp)
    var camp = test_building_place(BuildingType.work_camp, center - int2(12, 0))
    if (camp == 0) {
        camp = test_building_place(BuildingType.work_camp)
    }
    check_building_placed(camp, BuildingType.work_camp)
    let road = building_tile(camp) + int2(1, 0)
    let field = building_tile(farm)
    for (tile in fixed_array(road, field, field + int2(1, 0))) {
        test_make_road(tile.x, tile.y)
    }
    test_building_set_road_access(camp, road.x, road.y)
    test_building_set_road_access(farm, road.x, road.y)
    test_building_set_workers(farm, 0)
    building_at(farm).distance_from_entry = 1
    test_map_routing_update_land()

    test_plagues_set_locusts_countdown(500)
    check_not_equal(find_work(camp, road), farm, "the farm for a laborer during the plague")
    test_plagues_set_locusts_countdown(0)
    check_equal(find_work(camp, road), farm, "the farm for a laborer after the plague")
}

function check_save() {
    test_plagues_set_locusts_countdown(WAITS_FOR_FLOOD)
    check(test_save_memory(SAVE), "the city is saved")
    test_plagues_set_locusts_countdown(0)
    check(test_load_memory(SAVE), "the city is loaded")
    test_drop_memory_save(SAVE)
    check_equal(test_plagues_locusts_countdown(), WAITS_FOR_FLOOD, "the plague after loading")
}

[export]
function run_test() {
    let farm = start_farm_city()
    check_event()
    check_plague(farm)
    check_eating(farm)
    check_laborers()
    check_save()
    city_remove_figures(int(LOCUST))
}
