module market_hand_out

require ../buildings/bazaar_shopping.das

struct HandOutConfig {
    food_reserve : int = 6
    food_ration : int = 2
    food_kinds : int = 4
    goods_reserve : int = 2
    big_house_goods : int = 4
    by_level_goods : int = 8
    by_level_more_goods : int = 16
    by_level_people : int = 10
}

let hand_out = HandOutConfig()

function is_handed_out_whole(food : Resource) : bool {
    return food == Resource.grain || food == Resource.fish
}

function give_rations(var bazaar, house : Building) {
    let people = house.house_population
    let needed = house_model(next_level(house)).food_types.get()
    var kinds = needed > 0 ? min(needed + 1, hand_out.food_kinds) : 0
    for (slot in food_slots) {
        if (kinds == 0) {
            return
        }
        let food = allowed_food(slot)
        if (food == Resource.none || bazaar.bazaar_slot_stock(slot) == 0) {
            continue
        }
        let missing = min(people * hand_out.food_reserve - house.house_food(slot), people * hand_out.food_ration)
        if (missing <= 0) {
            continue
        }
        bazaar.give_to_house(house, slot, is_handed_out_whole(food) ? missing : missing / 2)
        kinds--
    }
}

function fill_one_food(var bazaar, house : Building) {
    let full = house.house_model().food_storage_multiplier.get() * house.house_highest_population
    var full_kinds = 0
    for (slot in food_slots) {
        if (house.house_food(slot) >= full) {
            full_kinds++
        }
    }
    if (full_kinds >= house_model(next_level(house)).food_types.get()) {
        return
    }
    for (slot in food_slots) {
        if (house.house_food(slot) < full && bazaar.bazaar_slot_stock(slot) > 0) {
            bazaar.give_to_house(house, slot, full)
            return
        }
    }
}

function give_goods(var bazaar, house : Building; reserve : int; note_demand : bool) {
    for (slot, need in goods_slots, goods_needs(next_level(house))) {
        if (need == 0) {
            continue
        }
        if (note_demand) {
            bazaar.set_bazaar_demand(slot, shopping.demand_days)
        }
        bazaar.give_to_house(house, slot, need * reserve - house.house_good(slot - goods_slots.x))
    }
}

function hand_out_market_goods(var walker : Figure) : int {
    var bazaar = walker.home
    let by_level = game_feature("gameplay_change_market_distribute_remake")
    let note_demand = game_feature("gameplay_change_bazaar_demand_from_trader")
    let goods_per_level = (game_feature("gameplay_houses_stockpile_more") ? hand_out.by_level_more_goods
        : hand_out.by_level_goods)
    return walker.each_inhabited_house_near($(var house : Building) {
        if (by_level) {
            fill_one_food(*bazaar, house)
            give_goods(*bazaar, house, goods_per_level * (house.house_highest_population / hand_out.by_level_people),
                note_demand)
        } else {
            give_rations(*bazaar, house)
            give_goods(*bazaar, house, house.size > 1 ? hand_out.goods_reserve * hand_out.big_house_goods
                : hand_out.goods_reserve, note_demand)
        }
    })
}
