module map

function is_open_water(tile : Tile) : bool {
    let terrain = tile.terrain()
    return (terrain & TERRAIN_WATER) != 0 && (terrain & TERRAIN_DIKE) == 0
}

function is_passable(tile : Tile; impassable : int) : bool {
    return tile.inside() && (tile.terrain() & impassable) == 0
}
