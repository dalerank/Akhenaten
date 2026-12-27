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

enum ConstableAction {
    created = 70
    requesting_weapons = 74
}

enum DentistAction {
    going_to_noble_house = 64
}

enum MarketTraderAction {
    roaming = 125
    returning = 126
}

enum NobleAction {
    roaming = 0
    returning = 1
}
