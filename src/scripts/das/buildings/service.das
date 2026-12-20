module service

require building_base public

function spawn_delay_by_workers(delays : int[5]; pct : int) : int {
    if (pct >= 100) {
        return delays[0]
    }
    if (pct >= 75) {
        return delays[1]
    }
    if (pct >= 50) {
        return delays[2]
    }
    if (pct >= 25) {
        return delays[3]
    }
    return delays[4]
}

struct ServiceBuilding : BuildingBase {
    function spawn_service_walker(figure_type : FigureType; action : int; spawn_delays : int[5]) {
        b.check_labor_problem()
        if (b.has_figure(BuildingSlot.service) || !b.has_road_access) {
            return
        }
        b.common_spawn_labor_seeker(int(b.params().min_houses_coverage))
        let pct = b.worker_percentage
        if (pct <= 0) {
            return
        }
        let delay = spawn_delay_by_workers(spawn_delays, pct)
        b.figure_spawn_delay = (b.figure_spawn_delay + 1) & 0xff
        if (b.figure_spawn_delay <= delay) {
            return
        }
        b.figure_spawn_delay = 0
        b.create_roaming_figure(figure_type, action, BuildingSlot.service)
    }
}
