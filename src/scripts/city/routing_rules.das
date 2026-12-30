module routing_rules

[config_table]
function routing_amphibia(var rows : building_penalty_table) {
    rows.add(building = BuildingType.festival_square, penalty = 0)
    rows.add(building = BuildingType.fort_ground, penalty = 0)
    rows.add(building = BuildingType.barley_farm, penalty = 0)
    rows.add(building = BuildingType.flax_farm, penalty = 0)
    rows.add(building = BuildingType.grain_farm, penalty = 0)
    rows.add(building = BuildingType.lettuce_farm, penalty = 0)
    rows.add(building = BuildingType.pomegranates_farm, penalty = 0)
    rows.add(building = BuildingType.chickpeas_farm, penalty = 0)
}

[config_table]
function routing_citizen(var rows : building_penalty_table) {
    rows.add(building = BuildingType.mud_gatehouse, penalty = 0)
    rows.add(building = BuildingType.roadblock, penalty = 0)
    rows.add(building = BuildingType.pyramid_entry_tile, penalty = 0)
    rows.add(building = BuildingType.ferry, penalty = 0)
    rows.add(building = BuildingType.fort_ground, penalty = 2)
    rows.add(building = BuildingType.festival_square, penalty = 2)
}
