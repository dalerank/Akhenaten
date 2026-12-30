module ptah

require engine_natives
require game/figures/frog
require game/figures/beast_raids

struct PtahRules {
    frog_plague_amount : int = 6
    refilled_input : int = 200
}

let ptah_rules = PtahRules()

struct Industry {
    building : BuildingType
    product : Resource = Resource.none
}

let SHIPWRIGHTS = Industry(building = BuildingType.shipwright)
let WEAVERS = Industry(building = BuildingType.weaver_workshop, product = Resource.linen)
let JEWELERS = Industry(building = BuildingType.jewels_workshop, product = Resource.luxury_goods)

let BLESSED_INDUSTRIES = fixed_array(SHIPWRIGHTS, WEAVERS, JEWELERS)

let CURSED_INDUSTRIES = fixed_array(
    Industry(building = BuildingType.gold_mine, product = Resource.gold),
    Industry(building = BuildingType.gemstone_mine, product = Resource.gems),
    Industry(building = BuildingType.clay_pit, product = Resource.clay),
    SHIPWRIGHTS,
    WEAVERS,
    JEWELERS
)

let BLESSED_GOODS = fixed_array(
    Resource.gems, Resource.clay, Resource.pottery, Resource.flax, Resource.linen, Resource.luxury_goods
)

function is_known() : bool {
    return god_known(int(God.god_ptah))
}

function in_city(industry : Industry) : bool {
    return (count_buildings(industry.building) > 0
        || (industry.product != Resource.none && count_active_industry(industry.product) > 0))
}

function each_in_random_industry(industries; action : block<(var b : Building) : void>) : bool {
    var found : array<BuildingType>
    for (industry in industries) {
        if (industry.in_city()) {
            found.push(industry.building)
        }
    }
    if (empty(found)) {
        return false
    }
    each_building(found[random_crt() % length(found)], $(var b : Building) {
        invoke(action, b)
    })
    return true
}

function refill_workshops() {
    BLESSED_INDUSTRIES.each_in_random_industry($(var b : Building) {
        let material = b.params().input.resource
        b.store_resource(material, max(0, ptah_rules.refilled_input - b.stored_resource(material)))
    })
}

function destroy_industry() : bool {
    let destroyed = CURSED_INDUSTRIES.each_in_random_industry($(var b : Building) {
        b.destroy_by_fire()
    })
    if (destroyed) {
        update_land_routing()
    }
    return destroyed
}

function blessed_goods_in(var yard : Building) : int {
    var total = 0
    for (goods in BLESSED_GOODS) {
        total += yard.stock(goods)
    }
    return total
}

function room_for(var yard : Building; goods : Resource) : int {
    let accepted = yard.storage_max_accept(int(goods))
    let limit = (yard.storage_state(int(goods)) == StorageState.accept
        ? accepted
        : min(accepted, yard.storage_max_get(int(goods))))
    return max(0, limit - yard.stock(goods))
}

function refill_yard() : bool {
    var chosen = 0
    var least = 0
    each_building(BuildingType.storage_yard, $(var yard : Building) {
        let total = yard.blessed_goods_in()
        if (total > 0 && (chosen == 0 || total < least)) {
            chosen = int(yard.id)
            least = total
        }
    })
    if (chosen == 0) {
        return false
    }

    var yard & = unsafe(get_building(chosen))
    var scarce = Resource.none
    for (goods in BLESSED_GOODS) {
        let stored = yard.stock(goods)
        if (stored > 0 && (scarce == Resource.none || stored < yard.stock(scarce))) {
            scarce = goods
        }
    }
    if (yard.num_workers > 0) {
        yard.put_stock(scarce, yard.room_for(scarce), true)
    }
    return true
}

function destroy_fullest_yard() : bool {
    var fullest = 0
    var most = 0
    each_building(BuildingType.storage_yard, $(var yard : Building) {
        if (yard.store_total >= most) {
            fullest = int(yard.id)
            most = yard.store_total
        }
    })
    if (fullest == 0) {
        return false
    }
    unsafe(get_building(fullest)).destroy_by_fire()
    update_land_routing()
    return true
}

function start_ptah_frogs() {
    start_frog_plague(ptah_rules.frog_plague_amount)
}

function start_scorpion_raid() : bool {
    return (game_feature("gameplay_ptah_scorpion_raid")
        && start_beast_raid(FigureType.scorpion, fixed_array(BuildingType.temple_ptah, BuildingType.temple_complex_ptah)))
}

[script_call]
function ptah_major_blessing() {
    show_god_text(int(God.god_ptah), refill_yard() ? "message_blessing_trade_from_ptah" : "message_blessing_from_ptah")
}

[script_call]
function ptah_minor_blessing() {
    if (is_known()) {
        refill_workshops()
    }
    popup_message("message_minor_blessing_from_ptah")
}

[script_call]
function ptah_major_curse() {
    if (random_crt() % 2 != 0) {
        start_ptah_frogs()
        popup_message("message_wrath_of_ptah_4")
    } elif (destroy_industry()) {
        popup_message("message_wrath_of_ptah_2")
    } elif (start_scorpion_raid()) {
        popup_message("message_wrath_of_ptah_scorpions")
    } else {
        popup_message("message_wrath_of_ptah")
    }
}

[script_call]
function ptah_minor_curse() {
    show_god_text(int(God.god_ptah), destroy_fullest_yard() ? "message_ptah_is_upset" : "message_wrath_of_ptah")
}
