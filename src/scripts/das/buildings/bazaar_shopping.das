module bazaar_shopping

require stores public
require ../figures/figure_data.das public

struct ShoppingConfig {
    search_distance : int = 40
    least_stock : int = 1
    load : int = 100
    max_buyers : int = 2
    max_stops : int = 3
    nearly_out_of_food : int = 50
    low_food : int = 600
    low_goods : int = 100
    full_main_food : int = 800
    full_food : int = 600
    full_goods : int = 400
}

struct Shelf {
    slots : range
    urgent_below : int
    low_below : int
}

struct Errand {
    slot : int = -1
    store_id : int
}

struct BuyersOut {
    count : int
    fetch_food : bool
    fetch_goods : bool
    fetched : bool[8]
}

struct BuyerTrip {
    slots : int8[4]
    bought : uint16[4]
    stops : uint8
    buys_food : uint8
    visited : uint16[3]
}

let shopping = ShoppingConfig()
let food_slots = range(0, 4)
let goods_slots = range(4, 8)
let all_slots = range(0, 8)
let bazaar_goods = fixed_array(Resource.pottery, Resource.luxury_goods, Resource.linen, Resource.beer)
let top_up_at = fixed_array(600, 400, 200, 100, 150, 100, 50, 25)
let buyer_slots = fixed_array(BuildingSlot.market_buyer, BuildingSlot.market_buyer_2)

function shelf_of(food : bool) : Shelf {
    return (food ? Shelf(slots = food_slots, urgent_below = shopping.nearly_out_of_food, low_below = shopping.low_food)
        : Shelf(slots = goods_slots, urgent_below = shopping.low_goods, low_below = shopping.low_goods))
}

function full_shelf(slot : int) : int {
    return slot == 0 ? shopping.full_main_food : slot < food_slots.y ? shopping.full_food : shopping.full_goods
}

function next_level(house : Building) : int {
    return min(house.house_level + 1, int(HouseLevel.palatial_estate))
}

function goods_needs(house_level : int) : int[4] {
    let model & = unsafe(house_model(house_level))
    return fixed_array(model.pottery.get(), model.jewelry.get(), model.linen.get(), model.beer.get())
}

function can_shop_at(bazaar : Building; store : Building) : bool {
    let network = int(bazaar.road_network_id)
    return (store.has_road_access
        && bazaar.tile.distance_to(store.tile) < shopping.search_distance
        && (store.params().flags.perimeter_access ? store.touches_network(network)
            : int(store.distance_from_entry) > 0 && int(store.road_network_id) == network)
        && store.serves_bazaars
        && (store.building_type != BuildingType.food_mill || store.num_workers > 0))
}

function mills_are_used() : bool {
    return game_feature("gameplay_enhanced_food_mill") && !kingdom_supplies_grain()
}

function comes_by_import(food : Resource) : bool {
    let status = trade_status(food)
    return !food.is_stockpiled && (status == TradeStatus.import || status == TradeStatus.import_as_needed)
}

struct StoreOffers {
    wanted : Resource[8]
    nearest : StoreSearch[8]

    function ask(bazaar : Building; kind : BuildingType) {
        var asks = false
        for (item in wanted) {
            asks ||= item != Resource.none
        }
        if (!asks) {
            return
        }
        each_building(kind, $(var store : Building) {
            if (!can_shop_at(bazaar, store)) {
                return
            }
            let distance = bazaar.tile.distance_to(store.tile)
            for (item, search in wanted, nearest) {
                if (item != Resource.none && store.stock(item) >= shopping.least_stock) {
                    search.consider(store, distance)
                }
            }
        })
    }

    function ask_for_food(bazaar : Building) {
        for (slot in food_slots) {
            wanted[slot] = allowed_food(slot)
        }
        if (mills_are_used()) {
            self.ask(bazaar, BuildingType.food_mill)
            for (slot in food_slots) {
                if (nearest[slot].building_id != 0) {
                    wanted[slot] = Resource.none
                }
            }
        }
        if (!kingdom_supplies_grain()) {
            self.ask(bazaar, BuildingType.granary)
        }
        for (slot in food_slots) {
            if (wanted[slot] != Resource.none && !comes_by_import(wanted[slot])) {
                wanted[slot] = Resource.none
            }
        }
    }

    function want_goods(bazaar : Building) {
        for (slot, item in goods_slots, bazaar_goods) {
            if (bazaar.bazaar_demand(slot) != 0 && !item.is_stockpiled) {
                wanted[slot] = item
            }
        }
    }

    function drop(slot : int) {
        nearest[slot] = StoreSearch()
    }

    function drop_unaccepted(bazaar : Building) {
        for (slot in all_slots) {
            if (!bazaar.bazaar_accepts_slot(slot)) {
                self.drop(slot)
            }
        }
    }
}

function store_of(offers : StoreOffers; slot : int) : int {
    return offers.nearest[slot].building_id
}

function find_stores(bazaar : Building; food, goods : bool) : StoreOffers {
    var offers = StoreOffers()
    if (food) {
        offers.ask_for_food(bazaar)
    }
    if (goods) {
        offers.want_goods(bazaar)
    }
    offers.ask(bazaar, BuildingType.storage_yard)
    return offers
}

function forget_demands(var bazaar : Building) {
    for (slot in goods_slots) {
        let days = bazaar.bazaar_demand(slot)
        if (days != 0) {
            bazaar.set_bazaar_demand(slot, days - 1)
        }
    }
}

function find_shopper_stores(var bazaar : Building; food : bool) : StoreOffers {
    var offers = find_stores(bazaar, food, !food)
    bazaar.forget_demands()
    offers.drop_unaccepted(bazaar)
    return offers
}

function lowest_slot(offers : StoreOffers; bazaar : Building; slots : range; is_low : block<(slot, stock : int) : bool>) : int {
    var chosen = -1
    var lowest = 0
    for (slot in slots) {
        let stock = bazaar.bazaar_slot_stock(slot)
        if (offers.store_of(slot) != 0 && invoke(is_low, slot, stock) && (chosen == -1 || stock < lowest)) {
            chosen = slot
            lowest = stock
        }
    }
    return chosen
}

function errand_for(offers : StoreOffers; slot : int) : Errand {
    return slot == -1 ? Errand() : Errand(slot = slot, store_id = offers.store_of(slot))
}

function first_errand(offers : StoreOffers; bazaar : Building; shelf : Shelf) : Errand {
    var chosen = offers.lowest_slot(bazaar, shelf.slots, $(slot, stock : int) : bool {
        return stock < shelf.urgent_below
    })
    if (chosen == -1) {
        for (slot in shelf.slots) {
            if (offers.store_of(slot) != 0 && bazaar.bazaar_slot_stock(slot) < shelf.low_below) {
                chosen = slot
            }
        }
    }
    return offers.errand_for(chosen)
}

function plan_trip(offers : StoreOffers; bazaar : Building; food : bool) : BuyerTrip {
    let shelf = shelf_of(food)
    var trip = BuyerTrip(buys_food = uint8(food ? 1 : 0))
    for (place in trip.slots) {
        place = int8(-1)
    }
    var count = 0
    for (empty in fixed_array(true, false)) {
        for (slot in shelf.slots) {
            let stock = bazaar.bazaar_slot_stock(slot)
            if (offers.store_of(slot) != 0 && stock < shelf.low_below && (stock == 0) == empty) {
                trip.slots[count] = int8(slot)
                count++
            }
        }
    }
    return trip
}

function next_store(var buyer : Figure; trip : BuyerTrip) : int {
    var bazaar = buyer.home
    if (int(trip.stops) >= shopping.max_stops || bazaar.building_type != BuildingType.bazaar) {
        return 0
    }
    let food = trip.buys_food != uint8(0)
    let offers = find_stores(*bazaar, food, !food)
    forget_demands(*bazaar)
    var store_id = 0
    var most_loads = 0
    for (place, bought in trip.slots, trip.bought) {
        let slot = int(place)
        if (slot < 0 || offers.store_of(slot) == 0) {
            continue
        }
        let loads = (full_shelf(slot) - bazaar.bazaar_slot_stock(slot) - int(bought)) / shopping.load
        if (loads > most_loads) {
            most_loads = loads
            store_id = offers.store_of(slot)
        }
    }
    return store_id
}

[script_call]
function next_buyer_store(id : int) : int {
    var buyer & = unsafe(get_figure(id))
    return next_store(buyer, *buyer.data(type<BuyerTrip>))
}

function is_working(f : Figure) : bool {
    return f.alive && int(f.action_state) >= 0
}

function is_buyer(f : Figure) : bool {
    return f.figure_type == FigureType.market_buyer && is_working(f)
}

function buyers_out(bazaar : Building) : BuyersOut {
    var out = BuyersOut()
    for (place in buyer_slots) {
        let buyer & = unsafe(bazaar.get_figure(place))
        if (!is_buyer(buyer)) {
            continue
        }
        let slot = buyer.collecting_item_id
        out.count++
        out.fetch_food ||= slot < food_slots.y
        out.fetch_goods ||= slot >= goods_slots.x && slot < goods_slots.y
        if (slot < all_slots.y) {
            out.fetched[slot] = true
        }
    }
    return out
}

function needs_food_variety(bazaar : Building) : bool {
    if (!game_feature("gameplay_enhanced_food_mill")) {
        return false
    }
    var possible = 0
    for (slot in food_slots) {
        if (allowed_food(slot) != Resource.none && bazaar.bazaar_accepts_slot(slot)) {
            possible++
        }
    }
    let desired = bazaar.bazaar_desired_variety
    return bazaar.bazaar_food_types < (possible > 0 ? min(desired, possible) : desired)
}

function waits_for_mill(bazaar : Building) : bool {
    if (!mills_are_used()) {
        return false
    }
    let least_variety = bazaar.bazaar_min_variety
    var ready = false
    var partial = false
    each_building(BuildingType.food_mill, $(var mill : Building) {
        if (!ready && can_shop_at(bazaar, mill)) {
            let variety = mill.food_variety
            ready = variety >= least_variety
            partial ||= variety > 0
        }
    })
    return partial && !ready
}

function next_errand(var bazaar : Building) : Errand {
    if (waits_for_mill(bazaar)) {
        return Errand()
    }
    let out = buyers_out(bazaar)
    var offers = find_stores(bazaar, true, true)
    offers.drop_unaccepted(bazaar)
    for (slot, fetched in all_slots, out.fetched) {
        if (fetched) {
            offers.drop(slot)
        }
    }
    let lowest <- $(slots : range) : int {
        return offers.lowest_slot(bazaar, slots, $(slot, stock : int) : bool {
            return stock <= top_up_at[slot]
        })
    }
    var slot = -1
    if (needs_food_variety(bazaar) || (out.fetch_goods && !out.fetch_food)) {
        slot = lowest(food_slots)
        slot = slot == -1 ? lowest(goods_slots) : slot
    } elif (out.fetch_food) {
        slot = lowest(goods_slots)
        slot = slot == -1 ? lowest(food_slots) : slot
    } else {
        slot = lowest(all_slots)
    }
    if (slot != -1 && out.count == 0) {
        bazaar.forget_demands()
    }
    return offers.errand_for(slot)
}
