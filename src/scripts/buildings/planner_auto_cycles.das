module planner_auto_cycles

let temples = fixed_array(
    BuildingType.temple_osiris, BuildingType.temple_ra, BuildingType.temple_ptah, BuildingType.temple_seth,
    BuildingType.temple_bast
)

let shrines = fixed_array(
    BuildingType.shrine_osiris, BuildingType.shrine_ra, BuildingType.shrine_ptah, BuildingType.shrine_seth,
    BuildingType.shrine_bast
)

function add_cycle(var cycles : auto_cycle_list; feature_name : string; buildings : BuildingType[]) {
    var row & = unsafe(cycles.add())
    with (row) {
        feature = feature_name
        for (building in buildings) {
            types.push(building)
        }
    }
}

[config_table]
function planner_auto_cycles(var t : planner_auto_cycles_t) {
    t.cycles.add_cycle("gameui_auto_cycle_temples", temples)
    t.cycles.add_cycle("gameui_auto_cycle_temples", shrines)
}
