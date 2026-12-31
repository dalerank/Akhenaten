module walker_actions

enum WaterCarrierAction {
    roaming = 72
    returning = 73
    attacked = 150
}

enum PhysicianAction {
    entering_home_old = 9
    going = 10
    created = 60
    entering_home = 61
    roaming = 62
    returning = 63
}

enum HerbalistAction {
    going = 1
    created = 2
    entering_home = 3
    roaming = 4
    returning = 5
    entering_home_old = 9
}

enum FiremanAction {
    created = 0
    entering_exiting = 1
    roaming = 2
    returning = 3
    going_to_fire = 4
    at_fire = 5
    going_to_enemy = 6
}

enum LawWalkerAction {
    created = 70
    entering_exiting = 71
    roaming = 72
    returning = 73
    requesting_weapons = 74
    chase = 76
}

enum NativeAction {
    going_to_meeting = 8
    returning = 9
    created = 10
    attacking = 11
}

enum DentistAction {
    going_to_noble_house = 64
    treating_nobles = 65
}

enum ArchitectAction {
    created = 1
    entering_exiting = 2
    roaming = 3
    returning = 4
    going_to_damage = 5
    entering_exiting_old = 9
}

enum TaxCollectorAction {
    created = 0
    entering_exiting = 1
    roaming = 2
    returning = 3
}

enum MarketBuyerAction {
    created = 144
    going_to_storage = 145
    returning = 146
    attacked = 150
}

enum MarketTraderAction {
    roaming = 125
    returning = 126
}

enum NobleAction {
    roaming = 0
    returning = 1
}

enum DrunkardAction {
    goto_senet_house = 9
    womit = 10
    return_home = 11
    created_sober = 12
    enter_senet_house = 13
    created = 14
}

enum TowerSentryAction {
    on_ferry = 6
    wait_for_ferry = 7
    attack = 150
    at_rest = 170
    patrolling = 171
    firing = 172
    returning = 173
    going_to_tower = 174
}

enum BallistaAction {
    looking = 180
    firing = 181
}

enum WarehouseCartAction {
    delivering_goods = 9
    created = 50
    delivering_resource = 51
    at_delivery_building = 52
    returning_empty = 53
    getting_food = 54
    at_granary_getting = 55
    returning_with_food = 56
    getting_resource = 57
    at_warehouse_getting_goods = 58
    returning_with_resource = 59
    unloading_at_home = 60
}
