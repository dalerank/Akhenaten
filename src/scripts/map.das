module map

function is_open_water(tile : Tile) : bool {
    let terrain = tile.terrain()
    return (terrain & TERRAIN_WATER) != 0 && (terrain & TERRAIN_DIKE) == 0
}

function is_deep_water(tile : Tile) : bool {
    return tile.is_surrounded_by(TERRAIN_WATER)
}

function random_water_near(tile : Tile; radius : int) : Tile {
    random_next()
    let first = random_byte() % 8
    for (i in range(8)) {
        let t = tile.neighbour((first + i) % 8)
        if (is_open_water(t)) {
            return t
        }
    }

    var best = tile
    var best_distance = radius + 1
    for (dy in range(-radius, radius + 1)) {
        for (dx in range(-radius, radius + 1)) {
            let distance = max(abs(dx), abs(dy))
            if (distance > 0 && distance < best_distance && is_open_water(tile + int2(dx, dy))) {
                best_distance = distance
                best = tile + int2(dx, dy)
            }
        }
    }
    return best
}

function is_passable(tile : Tile; impassable : int) : bool {
    return tile.inside() && (tile.terrain() & impassable) == 0
}
