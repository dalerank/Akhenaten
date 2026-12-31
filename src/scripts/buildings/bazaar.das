module bazaar

require building_base
require building_config
require bazaar_shopping
require ../figures/walker_actions.das
require ../look/visitor_paths.das

struct Config {
    fancy_desirability : int = 30
    buyer_days : int = 8
    demand_radius : int = 10
}

let settings = Config()

function note_house_demands(var bazaar : Building) {
    each_house_near(bazaar.tile, settings.demand_radius, $(var house : Building) {
        if (house.hsize == 0 || house.house_population <= 0) {
            return
        }
        for (slot, need in goods_slots, goods_needs(next_level(house))) {
            if (need != 0) {
                bazaar.set_bazaar_demand(slot, shopping.demand_days)
            }
        }
    })
}

function clear_buyer_slot(var bazaar : Building; place : BuildingSlot) {
    var holder & = unsafe(bazaar.get_figure(place))
    if (is_working(holder)) {
        return
    }
    if (int(holder.id) != 0) {
        holder.poof()
    }
    bazaar.clear_slot(place)
}

function send_buyer(var bazaar : Building; place : BuildingSlot; errand : Errand) : Figure? {
    bazaar.bazaar_fetch_slot = errand.slot
    return bazaar.create_figure_with_destination(FigureType.market_buyer, get_building(errand.store_id),
        int(MarketBuyerAction.going_to_storage), place)
}

function send_shopper(var bazaar : Building; place : BuildingSlot; food : bool) {
    if (is_buyer(bazaar.get_figure(place))) {
        return
    }
    bazaar.clear_buyer_slot(place)
    let offers = find_shopper_stores(bazaar, food)
    let errand = offers.first_errand(bazaar, shelf_of(food))
    if (errand.slot == -1) {
        return
    }
    var buyer = bazaar.send_buyer(place, errand)
    if (buyer != null) {
        let trip = offers.plan_trip(bazaar, food)
        *buyer.data(type<BuyerTrip>) = trip
        buyer.collecting_item_id = int(trip.slots[0])
    }
}

function send_next_buyer(var bazaar : Building) {
    if (buyers_out(bazaar).count >= shopping.max_buyers) {
        return
    }
    for (place in buyer_slots) {
        if (is_buyer(bazaar.get_figure(place))) {
            continue
        }
        bazaar.clear_buyer_slot(place)
        let errand = next_errand(bazaar)
        if (errand.slot != -1) {
            var buyer = bazaar.send_buyer(place, errand)
            if (buyer != null) {
                buyer.collecting_item_id = errand.slot
            }
        }
        return
    }
}

[script_call]
function bazaar_shopper_store(id : int; food : bool) : int {
    var bazaar & = unsafe(get_building(id))
    return find_shopper_stores(bazaar, food).first_errand(bazaar, shelf_of(food)).store_id
}

[script_call]
function bazaar_next_item(id : int) : int {
    return next_errand(get_building(id)).slot
}

[script_call]
function bazaar_next_store(id : int) : int {
    return next_errand(get_building(id)).store_id
}

[script_call]
function bazaar_buyers(id : int) : int {
    return buyers_out(get_building(id)).count
}

[script_call]
function bazaar_max_buyers() : int {
    return shopping.max_buyers
}

[script_call]
function bazaar_item_is_fetched(id, slot : int) : bool {
    return buyers_out(get_building(id)).fetched[slot]
}

[script_call]
function bazaar_waits_for_mill(id : int) : bool {
    return waits_for_mill(get_building(id))
}

[script_call]
function clear_bazaar_slot(id, place : int) {
    clear_buyer_slot(get_building(id), unsafe(reinterpret<BuildingSlot>(place)))
}

[building(type=bazaar)]
struct Bazaar : BuildingBase {
    function config(var p : building_static_params) {
        p {
            building_size = 2
            cost = (8, 15, 30, 50, 100)
            laborers = 5
            fire_risk = 4
            damage_risk = 2
            min_houses_coverage = 50
            overlay = Overlay.bazaar_access
            info_sound = "Wavs/MARKET.WAV"
            city_sound = "market"

            meta { text_id = 97; help_link = "message_bazaar_history" }
            flags { is_food = true; keeps_visitor_paths = true }
            desirability { value = -2; step = 1; step_size = 1; radius = 6 }

            animations {
                Anim preview { pack = Pack.general; id = 22 }
                Anim base { pack = Pack.general; id = 22 }
                Anim base_work { pack = Pack.general; id = 22 }
                Anim fancy { pack = Pack.general; id = 45 }
                Anim fancy_work { pack = Pack.general; id = 45 }
                Anim minimap { pack = Pack.general; id = 149; offset = 160 }
            }

            bazaar {
                fancy_treshold_desirability = uint8(settings.fancy_desirability)
                food_variety_target = 2
            }
        }
    }

    function total_stock() : int {
        var total = 0
        for (slot in all_slots) {
            total += b.bazaar_slot_stock(slot)
        }
        return total
    }

    function has_trader() : bool {
        return b.get_figure(BuildingSlot.service).figure_type == FigureType.market_trader
    }

    function has_second_trader() : bool {
        let second & = get_figure(b.bazaar_second_trader_id)
        return second.alive && second.figure_type == FigureType.market_trader
    }

    function keep_second_trader(stock : int) {
        let second & = get_figure(b.bazaar_second_trader_id)
        if (!second.alive || second.home_building_id != b.id
            || (second.figure_type != FigureType.market_trader && second.figure_type != FigureType.labor_seeker)) {
            b.bazaar_second_trader_id = 0
        }
        if (b.bazaar_second_trader_id == 0 && stock > 0 && b.tile.desirability() > settings.fancy_desirability) {
            var trader = figure_create(FigureType.market_trader, b.road_access.valid ? b.road_access : b.tile,
                b.roam_direction)
            trader.action_state = int16(int(MarketTraderAction.roaming))
            trader.roam_from(*b)
            b.bazaar_second_trader_id = int(trader.id)
        }
    }

    function send_buyers() {
        if (game_feature.gameplay_change_bazaar_multi_buyers) {
            send_next_buyer(*b)
            return
        }
        send_shopper(*b, BuildingSlot.market_buyer, true)
        send_shopper(*b, BuildingSlot.market_buyer_2, false)
    }

    function spawn_figure() {
        b.check_labor_problem()
        if (!b.has_road_access) {
            return
        }
        b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        let stock = self.total_stock()
        self.keep_second_trader(stock)
        let turn = next_bazaar_turn()
        let delay = b.figure_spawn_timer()
        if (delay == -1) {
            return
        }
        b.figure_spawn_delay = b.figure_spawn_delay + 1
        let trader_due = b.figure_spawn_delay > delay
        if (trader_due) {
            b.figure_spawn_delay = 0
        }
        if (!game_feature.gameplay_change_bazaar_demand_from_trader
            && (stock == 0 || self.has_trader() || self.has_second_trader())) {
            note_house_demands(*b)
        }
        let buyers_due = (game_feature.gameplay_change_bazaar_buyer_spawn_timer ? trader_due
            : game_day() % settings.buyer_days == turn % settings.buyer_days)
        if (buyers_due) {
            self.send_buyers()
        }
        if (trader_due && stock > 0 && !self.has_trader()) {
            b.create_roaming_figure(FigureType.market_trader, int(MarketTraderAction.roaming), BuildingSlot.service)
        }
    }

    function draw_visitor_paths() {
        b.draw_walker_paths([
            PathLook(walker = FigureType.market_buyer, color = COLOR_MASK_RED, dots = true, shift = 5),
            PathLook(walker = FigureType.market_trader, color = COLOR_MASK_GREEN, dots = true)])
    }
}
