module bast

require engine_natives
require crt_sort
require game/buildings/bazaar_shopping
require game/figures/beast_raids

struct BastRules {
    cursed_houses : int = 20
    highest_happiness : int = 50
    happiness_loss : int = 5
    health_loss : int = 10
    house_food_per_person : int = 6
    house_goods : int = 2
    big_house_goods : int = 8
    bazaar_grain : int = 800
    bazaar_food : int = 600
    bazaar_goods : int = 400
    most_in_bazaar : int = 20000
}

let bast_rules = BastRules()

function level_of(house : int) : int {
    return building_at(house).house_level
}

function find_cursed_houses() : array<int> {
    var houses : array<int>
    each_building($(var b : Building) {
        if (b.is_house) {
            houses.push(int(b.id))
        }
    })

    let count = min(length(houses), bast_rules.cursed_houses)
    var cursed : array<int>
    for (i in range(count)) {
        cursed.push(houses[i])
    }
    if (count < bast_rules.cursed_houses) {
        return <- cursed
    }

    crt_sort(cursed, 0, count - 1, $(a, b : int) => level_of(a) - level_of(b))
    for (i in range(count, length(houses))) {
        let level = level_of(houses[i])
        if (level <= level_of(cursed[count - 1])) {
            continue
        }
        var place = 0
        while (level_of(cursed[place]) >= level) {
            place++
        }
        cursed.push(houses[i], place)
        cursed.pop()
    }
    return <- cursed
}

function destroy_houses() : bool {
    let cursed <- find_cursed_houses()
    for (house in cursed) {
        unsafe(get_building(house)).destroy_by_fire()
    }
    if (!empty(cursed)) {
        update_land_routing()
    }
    return !empty(cursed)
}

function start_lion_raid() : bool {
    return (game_feature.gameplay_bast_lion_raid
        && start_beast_raid(FigureType.lion,
            fixed_array(BuildingType.temple_bast, BuildingType.temple_complex_bast, BuildingType.zoo)))
}

function start_bast_plague() {
    if (!game_feature.gameplay_change_remake_disease) {
        infect_city()
        return
    }

    houses_limit_happiness(bast_rules.highest_happiness)
    houses_change_happiness(-bast_rules.happiness_loss)
    change_city_health(-bast_rules.health_loss)
    religion().bast_curse_active = true
    var people = 0
    each_house($(var house : Building) {
        people += house.is_main ? max(0, int(house.house_population)) : 0
    })
    start_disease(people, 0)
}

function refill_house(var house : Building) {
    for (slot in food_slots) {
        if (house.house_food(slot) > 0) {
            house.set_house_food(slot, house.house_population * bast_rules.house_food_per_person)
        }
    }
    let supplies = house.size > 1 ? bast_rules.big_house_goods : bast_rules.house_goods
    for (good, need in count(), goods_needs(house.house_level)) {
        if (house.house_good(good) > 0) {
            house.set_house_good(good, need * supplies)
        }
    }
}

function blessed_shelf(slot : int) : int {
    if (slot >= goods_slots.x) {
        return bast_rules.bazaar_goods
    }
    return allowed_food(slot) == Resource.grain ? bast_rules.bazaar_grain : bast_rules.bazaar_food
}

function refill_bazaar(var bazaar : Building) {
    for (slot in all_slots) {
        let stock = bazaar.bazaar_slot_stock(slot)
        if (stock > 0) {
            let blessed = min(max(blessed_shelf(slot), stock * 2), bast_rules.most_in_bazaar)
            bazaar.add_market_goods(slot, blessed - stock)
        }
    }
}

function refill_houses_and_bazaars() {
    each_building($(var b : Building) {
        if (b.is_house) {
            refill_house(b)
        } elif (b.building_type == BuildingType.bazaar) {
            refill_bazaar(b)
        }
    })
}

[script_call]
function bast_major_blessing() {
    refill_houses_and_bazaars()
    show_god_text(int(God.god_bast), "message_blessing_from_bast")
}

[script_call]
function bast_minor_blessing() {
    festival().planned_god = int(God.god_osiris)
    festival().planned_size = int(FestivalType.bast_special)
    festival().months_till_next = 1
    festival().first_festival_effect_months = 1
    for (god in fixed_array(God.god_ra, God.god_ptah, God.god_seth)) {
        god_festival_held(int(god))
    }
    popup_message("message_small_blessing_from_bast")
}

[script_call]
function bast_major_curse() {
    if (destroy_houses()) {
        popup_message("message_wrath_of_bast")
    } elif (start_lion_raid()) {
        popup_message("message_wrath_of_bast_lions")
    } else {
        popup_message("message_wrath_of_bast_2")
    }
}

[script_call]
function bast_minor_curse() {
    start_bast_plague()
    show_god_text(int(God.god_bast), "message_bast_is_upset")
}
