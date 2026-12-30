module market_buyer_walker

require service_walker
require walker_actions
require figure_config
require market_hand_out
require ../buildings/bazaar_shopping.das

struct Config {
    most_food_loads : int = 8
    most_goods_loads : int = 4
    errand_main_food : int = 700
    errand_goods : int = 200
    rest_after_trip : int = 3
}

let settings = Config()

function loads_in(stock, most : int) : int {
    return stock <= 0 || most <= 0 ? 0 : clamp(stock / shopping.load, 1, most)
}

function room_in(bazaar : Building; slot, full : int) : int {
    return bazaar.building_type == BuildingType.bazaar ? full - bazaar.bazaar_slot_stock(slot) : 0
}

function take_goods(var buyer : Figure; var store : Building; slot, amount, boys : int) {
    store.take_stock(item_of(slot), amount)
    buyer.collecting_item_id = slot
    var leader = int(buyer.id)
    for (_boy in range(boys)) {
        var boy = figure_create(FigureType.delivery_boy, buyer.tile, DIR_TOP_RIGHT)
        boy.leading_figure_id = leader
        boy.collecting_item_id = slot
        boy.set_home(*buyer.home)
        leader = int(boy.id)
    }
}

function take_loads(var buyer : Figure; var store : Building; slot, loads : int) : int {
    if (loads > 0) {
        buyer.take_goods(store, slot, loads * shopping.load, loads)
    }
    return loads * shopping.load
}

function buy_from_list(var buyer : Figure; var trip : BuyerTrip; var store : Building) {
    for (place, bought in trip.slots, trip.bought) {
        let slot = int(place)
        if (slot < 0 || item_of(slot).is_stockpiled) {
            continue
        }
        let missing = room_in(*buyer.home, slot, full_shelf(slot)) - int(bought)
        if (missing > 0) {
            let most = slot < food_slots.y ? settings.most_food_loads : settings.most_goods_loads
            let loads = min(loads_in(store.stock(item_of(slot)), most), missing / shopping.load + 1)
            bought = uint16(int(bought) + buyer.take_loads(store, slot, loads))
        }
    }
    let stop = int(trip.stops)
    if (stop < shopping.max_stops) {
        trip.visited[stop] = uint16(store.id)
    }
    trip.stops = uint8(stop + 1)
}

function has_bought(trip : BuyerTrip) : bool {
    for (bought in trip.bought) {
        if (bought != uint16(0)) {
            return true
        }
    }
    return false
}

function shop_by_list(var buyer : Figure; var store : Building) {
    var trip & = unsafe(*buyer.data(type<BuyerTrip>))
    var next = 0
    if (int(store.id) != 0) {
        buyer.buy_from_list(trip, store)
        next = next_store(buyer, trip)
    }
    if (next != 0) {
        buyer.set_destination_building(next)
        buyer.advance_action(int(MarketBuyerAction.going_to_storage))
    } elif (trip.has_bought()) {
        buyer.advance_action(int(MarketBuyerAction.returning))
    } else {
        buyer.poof()
    }
}

function fetch_food(var buyer : Figure; var store : Building; slot : int) : bool {
    let full = slot == food_slots.x ? settings.errand_main_food : full_shelf(slot)
    let room = room_in(*buyer.home, slot, full) / shopping.load
    return buyer.take_loads(store, slot, loads_in(store.stock(item_of(slot)), room)) > 0
}

function scarce_food(bazaar : Building; var store : Building; taken : bool[4]) : int {
    return bazaar.lowest_slot(food_slots, $(slot, stock : int) : bool {
        return (!taken[slot] && stock <= top_up_at[slot] && bazaar.bazaar_accepts_slot(slot)
            && store.stock(item_of(slot)) >= shopping.least_stock)
    })
}

function fetch_foods(var buyer : Figure; var store : Building) : bool {
    let at_mill = store.building_type == BuildingType.food_mill
    var taken : bool[4]
    var slot = buyer.collecting_item_id
    if (!buyer.fetch_food(store, slot)) {
        slot = at_mill ? scarce_food(*buyer.home, store, taken) : -1
        if (slot == -1 || !buyer.fetch_food(store, slot)) {
            return false
        }
    }
    taken[slot] = true
    if (!at_mill || !game_feature("gameplay_enhanced_food_mill")) {
        return true
    }
    for (_kind in range(1, buyer.home.bazaar_desired_variety)) {
        slot = scarce_food(*buyer.home, store, taken)
        if (slot == -1 || !buyer.fetch_food(store, slot)) {
            break
        }
        taken[slot] = true
    }
    return true
}

function fetch_goods(var buyer : Figure; var store : Building) {
    let slot = buyer.collecting_item_id
    let amount = min(store.stock(item_of(slot)), settings.errand_goods)
    if (amount > 0) {
        buyer.take_goods(store, slot, amount, (amount + shopping.load - 1) / shopping.load)
    }
}

function run_errand(var buyer : Figure; var store : Building) {
    if (buyer.collecting_item_id < food_slots.y) {
        buyer.fetch_foods(store)
    } else {
        buyer.fetch_goods(store)
    }
}

function rest_bazaar(var bazaar : Building; buyer : Figure) {
    for (place in buyer_slots) {
        let other & = unsafe(bazaar.get_figure(place))
        if (other.id != buyer.id && is_buyer(other)) {
            return
        }
    }
    bazaar.figure_spawn_delay = -settings.rest_after_trip
}

[script_call]
function buyer_fetches_food(buyer_id, store_id : int) : bool {
    return fetch_foods(unsafe(get_figure(buyer_id)), unsafe(get_building(store_id)))
}

[script_call]
function buyer_comes_home(buyer_id : int) {
    var buyer & = unsafe(get_figure(buyer_id))
    rest_bazaar(*buyer.home, buyer)
}

[figure(type=market_buyer)]
struct MarketBuyerWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.bazaar_access
            category = FigureCategory.citizen
            max_damage = 10
            terrain_usage = TerrainUsage.roads
            record_path = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 16; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 17; max_frames = 8; loop = false }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.market_buyer) }
            }

            sounds {
                Sound buyer_goto_store { file = "mkt_buyer_e01.wav"; text = "#buyer_goto_store" }
                Sound buyer_back_to_market { file = "mkt_buyer_e02.wav"; text = "#buyer_back_to_market" }
                Sound buyer_city_has_low_health { file = "mkt_buyer_g01.wav"; text = "#buyer_city_has_low_health" }
                Sound buyer_no_food_in_city { file = "mkt_buyer_g02.wav"; text = "#buyer_no_food_in_city" }
                Sound buyer_city_have_no_army { file = "mkt_buyer_g03.wav"; text = "#buyer_city_have_no_army" }
                Sound buyer_much_unemployments { file = "mkt_buyer_g04.wav"; text = "#buyer_much_unemployments" }
                Sound buyer_gods_are_angry { file = "mkt_buyer_g05.wav"; text = "#buyer_gods_are_angry" }
                Sound buyer_city_is_bad_reputation { file = "mkt_buyer_g06.wav"; text = "#buyer_city_is_bad_reputation" }
                Sound buyer_too_much_unemployments { file = "mkt_buyer_g07.wav"; text = "#buyer_too_much_unemployments" }
                Sound buyer_low_entertainment { file = "mkt_buyer_g08.wav"; text = "#buyer_low_entertainment" }
                Sound buyer_city_is_good { file = "mkt_buyer_g09.wav"; text = "#buyer_city_is_good" }
                Sound buyer_city_is_amazing { file = "mkt_buyer_g10.wav"; text = "#buyer_city_is_amazing" }
            }
        }
    }

    function before_action() {
        let home = f.home
        if (home.state != BuildingState.valid
            || (!home.slot_holds(BuildingSlot.market_buyer, *f) && !home.slot_holds(BuildingSlot.market_buyer_2, *f))) {
            f.poof()
        }
    }

    function go_shopping() {
        let by_list = !game_feature("gameplay_change_bazaar_multi_buyers")
        var store = f.target_building
        let arrived = by_list ? MarketBuyerAction.going_to_storage : MarketBuyerAction.returning
        if (!f.walk_to_building(*store, int(arrived), by_list ? int(MarketBuyerAction.returning) : -1)) {
            return
        }
        f.hand_path_to(*store)
        f.record_new_path()
        if (by_list) {
            f.shop_by_list(*store)
        } else {
            f.run_errand(*store)
        }
    }

    function action() {
        let state = int(f.action_state)
        if (state == int(MarketBuyerAction.going_to_storage)) {
            self.go_shopping()
        } elif (state == int(MarketBuyerAction.returning)) {
            if (f.return_home(TerrainUsage.roads, -1)) {
                f.hand_path_to_home()
                rest_bazaar(*f.home, *f)
            }
        } elif (state == int(MarketBuyerAction.attacked)) {
            f.kill()
        }
    }

    function acquire_attack() {
        f.kill()
    }

    function provide_service() : int {
        return game_feature("gameplay_buyers_dont_distribute") ? 0 : hand_out_market_goods(*f)
    }

    function phrase_key() : string {
        var keys : array<string>
        let state = int(f.action_state)
        if (state == int(MarketBuyerAction.going_to_storage)) {
            keys.push("buyer_goto_store")
        } elif (state == int(MarketBuyerAction.returning)) {
            keys.push("buyer_back_to_market")
        }
        let sentiment = city().sentiment
        keys.add_if(city().health < 30, "buyer_city_has_low_health")
        keys.add_if(mood_is(LowMoodReason.no_food), "buyer_no_food_in_city")
        keys.add_if(mood_is(LowMoodReason.no_jobs), "buyer_much_unemployments")
        keys.add_if(no_army(), "buyer_city_have_no_army")
        keys.add_if(gods_are_angry(), "buyer_gods_are_angry")
        keys.add_if(low_reputation(), "buyer_city_is_bad_reputation")
        keys.add_if(high_unemployment(), "buyer_too_much_unemployments")
        keys.add_if(low_entertainment(), "buyer_low_entertainment")
        if (sentiment > 90) {
            keys.push("buyer_city_is_amazing")
        } elif (sentiment > 50) {
            keys.push("buyer_city_is_good")
        }
        return keys.pick("buyer_city_is_good")
    }
}
