module recruiter_orders

require building_data

enum Priority {
    towers = 0
    forts = 1
}

struct RecruiterData {
    priority : uint8
}

function recruiter_priority(var b : Building) : Priority {
    return (b.building_type == BuildingType.recruiter
        ? unsafe(reinterpret<Priority>(int(b.data(type<RecruiterData>).priority))) : Priority.towers)
}

function set_recruiter_priority(var b : Building; priority : int) {
    if (b.building_type == BuildingType.recruiter) {
        b.data(type<RecruiterData>).priority = uint8(priority)
    }
}
