module ghost_tiles

function draw_tile(var p : PlannerPreview; tile : Tile; blocked : bool) {
    p.draw_flat_tile(tile.pixel(), blocked ? COLOR_MASK_RED_30 : COLOR_MASK_GREEN_30)
}

function is_footprint_blocked(tile : Tile; size, restricted : int) : bool {
    for (i in range(size * size)) {
        if (tile.footprint_tile(i).is_blocked_for_building(restricted)) {
            return true
        }
    }
    return false
}

function draw_footprint(var p : PlannerPreview; tile : Tile; size, restricted : int; fully_blocked : bool) {
    for (i in range(size * size)) {
        let part = tile.footprint_tile(i)
        p.draw_tile(part, fully_blocked || part.is_blocked_for_building(restricted))
    }
}
