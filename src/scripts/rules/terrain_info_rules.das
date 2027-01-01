module terrain_info_rules

function marked_kind(tile : Tile) : TerrainInfoType {
    return (tile.has_terrain(TERRAIN_ROCK) ? TerrainInfoType.earthquake
        : tile.has_terrain(TERRAIN_ROAD) ? TerrainInfoType.plaza
        : TerrainInfoType.empty)
}

function floodplain_kind(tile : Tile) : TerrainInfoType {
    return (tile.has_terrain(TERRAIN_WATER) ? TerrainInfoType.floodplain_submerged
        : tile.has_terrain(TERRAIN_ROAD) ? TerrainInfoType.road
        : TerrainInfoType.floodplain)
}

function rock_kind(tile : Tile) : TerrainInfoType {
    return (tile == city_entry_flag() ? TerrainInfoType.entry_flag
        : tile == city_exit_flag() ? TerrainInfoType.exit_flag
        : tile.has_terrain(TERRAIN_ORE) ? TerrainInfoType.ore_rock
        : TerrainInfoType.rock)
}

function wall_kind(tile : Tile) : TerrainInfoType {
    return (tile.wall_type == BuildingType.brick_wall ? TerrainInfoType.brick_wall
        : tile.wall_type == BuildingType.wall ? TerrainInfoType.strong_wall
        : TerrainInfoType.mud_wall)
}

[script_call]
function terrain_info_kind(at : int2; has_building : bool) : TerrainInfoType {
    let tile = Tile(at.x, at.y)
    let covered = tile.has_terrain(TERRAIN_BUILDING)
    return (!has_building && tile.is_bridge() ? TerrainInfoType.bridge
        : tile.is_plaza_or_earthquake() ? marked_kind(tile)
        : tile.has_terrain(TERRAIN_TREE) ? TerrainInfoType.tree
        : tile.has_terrain(TERRAIN_DIKE) ? TerrainInfoType.dike
        : !has_building && tile.has_terrain(TERRAIN_FLOODPLAIN) ? floodplain_kind(tile)
        : tile.has_terrain(TERRAIN_MARSHLAND) ? TerrainInfoType.marshland
        : tile.has_terrain(TERRAIN_DUNE) ? TerrainInfoType.dunes
        : tile.has_terrain(TERRAIN_ROCK) ? rock_kind(tile)
        : tile.has_terrain(TERRAIN_WATER) && !covered ? TerrainInfoType.water
        : tile.has_terrain(TERRAIN_SHRUB) ? TerrainInfoType.shrub
        : tile.has_terrain(TERRAIN_GARDEN) ? TerrainInfoType.garden
        : tile.has_terrain(TERRAIN_ROAD) && !covered ? TerrainInfoType.road
        : tile.has_terrain(TERRAIN_CANAL) ? TerrainInfoType.canal
        : tile.has_terrain(TERRAIN_WALL) ? wall_kind(tile)
        : !has_building && tile.has_terrain(TERRAIN_RUBBLE) ? TerrainInfoType.rubble
        : TerrainInfoType.empty)
}
