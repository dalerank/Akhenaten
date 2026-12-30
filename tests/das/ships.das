module ships shared public

require tests/invasions public

let LAKE_SIZE = int2(20, 8)
let LANDING_POINT = int2(-8, -1)
let FLEET_POINT = int2(4)

function act_until(id, ticks : int; ready : block<() : bool>) : bool {
    for (_ in range(ticks)) {
        if (invoke(ready)) {
            return true
        }
        test_figure_action_perform(id)
    }
    return invoke(ready)
}

function is_afloat(ship : int) : bool {
    return is_alive(ship) && test_figure_is_dying(ship) == 0
}

function start_lake_session(size : int2 = LAKE_SIZE) {
    test_reload_city_session()
    test_clear_enemy_formations()
    let center = map_center()
    test_make_lake(center.x - size.x / 2, center.y, size.x, size.y)
    test_invasion_points_clear()
}

function set_sea_invasion_points(sea : int2) {
    test_invasion_sea_point_set(0, sea.x, sea.y)
    let landing = map_center() + LANDING_POINT
    test_disembark_point_add(landing.x, landing.y)
}

function start_sea_invasion(soldiers : int) : array<int> {
    start_lake_session()
    set_sea_invasion_points(map_center() + int2(8, 6))
    check(test_sea_invasion_start(EnemyType.hittite, soldiers) != 0, "{soldiers} soldiers come by sea")
    return <- figures_of(FigureType.enemy_hittite_transport_ship)
}

function set_river(entry, exit : int2) {
    test_set_scenario_river_points(entry.x, entry.y, exit.x, exit.y)
}

struct PlayerTransport {
    ship : int
    company : int
}

function create_player_transport(soldiers : int) : PlayerTransport {
    test_reload_city_session()
    let ship = test_player_transport_spawn_for_embark(soldiers)
    let company = test_player_transport_company_id()
    check(ship != 0 && company != 0, "a moored transport and {soldiers} soldiers on the shore")
    check_equal(transport_ship_has_troops(ship), 0, "soldiers on board before the order")
    return PlayerTransport(ship = ship, company = company)
}

function player_transport_water() : int2 {
    return int2(test_player_transport_water_x(), test_player_transport_water_y())
}

function board(transport : PlayerTransport) {
    let ship = transport.ship
    transport_ship_embark(ship, transport.company)
    check_equal(figure_get_action_state(ship), int(TransportShipAction.going_to_legion), "the ship goes for its company")
    check(act_until(ship, 40, $() => transport_ship_has_troops(ship) != 0), "the company goes on board")
}

function place_shipyard() : int {
    test_reload_city_session()
    test_set_treasury(10000)
    allow_building(BuildingType.shipwright)
    let yard = test_shoreline_building_place(BuildingType.shipwright, 3)
    check(yard != 0, "the shipwright is placed")
    test_building_set_workers(yard, 20)
    return yard
}

function check_repair(yard, ship : int) {
    test_figure_set_damage(ship, 40)
    building_at(yard).store_resource(Resource.timber, 100)
    check_equal(test_shipyard_queue_ship(yard, ship), 1, "the ship waits for the shipwright")
    test_building_update_day(yard)
    check_equal(test_shipyard_is_reparing(yard), 1, "the shipwright repairs")
    check_equal(test_shipyard_repair_fid(yard), ship, "the ship under repair")
    let timber = building_at(yard).stored_resource(Resource.timber)
    let damage = test_figure_get_damage(ship)
    test_building_update_day(yard)
    check_equal(building_at(yard).stored_resource(Resource.timber), timber - 1, "timber after a day of repair")
    check(test_figure_get_damage(ship) < damage, "the damage after a day of repair, {damage} before")
}

function place_wharf(kind : BuildingType; size, workers : int) : int {
    set_feature("gameplay_change_global_labour", false)
    test_reload_city_session()
    test_set_treasury(10000)
    test_set_city_population(500)
    allow_building(kind)
    let wharf = test_shoreline_building_place(kind, size)
    check(wharf != 0, "{kind} is placed")
    test_building_set_workers(wharf, workers)
    test_building_force_road_access(wharf)
    return wharf
}

function check_wharf_walkers(wharf : int) {
    let boat = int(BuildingSlot.boat)
    test_building_set_figure_slot(wharf, boat, create_figure(FigureType.cart_pusher, int2(10)))
    test_building_set_houses_covered(wharf, 100)
    test_building_spawn_figure(wharf)
    check_equal(test_building_figure_id(wharf, boat), 0, "a wharf forgets a cart pusher in the place of its ship")
    city_remove_figures(int(FigureType.labor_seeker))
    test_building_set_houses_covered(wharf, 0)
    test_building_spawn_figure(wharf)
    check(test_building_figure_id(wharf, int(BuildingSlot.labor_seeker)) > 0, "a wharf without houses near seeks labor")
}

function request_ships(wharf : int) {
    test_building_set_open_water_access(wharf, 1)
    test_building_set_figure_slot(wharf, int(BuildingSlot.boat), 0)
    test_city_buildings_update_counters()
}

function landing_of(ship : int) : int2 {
    return int2(test_enemy_transport_landing_x(ship), test_enemy_transport_landing_y(ship))
}

function start_fleet(enemy : EnemyType; soldiers, warships : int) {
    start_lake_session()
    set_sea_invasion_points(map_center() + FLEET_POINT)
    let army = ForeignArmy(enemy = enemy, size = soldiers, invasion_id = 23, via_sea = 1, sea_point = 0,
        warships = warships)
    check(start_foreign_army_invasion(army) > 0, "{enemy} come by sea with {soldiers} soldiers and {warships} warships")
}
