log_info("akhenaten: building monument prototype started")

/* Constructor, prototype chain, methods: native (js_register_monument). */

Monument.property.variant = { }

// Walks the multipart chain (same coverage as map_grid_get_tiles(main, 0)).
Monument.prototype.foreach_tile = function(fn) {
    var part = city.get_building(this.id)
    var guard = 0
    while (part && guard < 128) {
        guard++
        var origin = part.tile
        var size = part.size
        for (var dx = 0; dx < size; dx++) {
            for (var dy = 0; dy < size; dy++) {
                fn({ x: origin.x + dx, y: origin.y + dy })
            }
        }
        if (!part.next_part_building_id) {
            break
        }
        part = city.get_building(part.next_part_building_id)
    }
}

Monument.prototype.weight_btype = function() {
    return monument_weight_btype(this.id)
}
