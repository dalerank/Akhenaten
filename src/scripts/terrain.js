log_info("akhenaten: terrain.js started")

terrain = {
    is: function(tile, mask) {
        return __map_terrain_is(tile, mask)
    }

    add: function(tile, mask) {
        __map_terrain_add(tile, mask)
    }

    remove: function(tile, mask) {
        __map_terrain_remove(tile, mask)
    }

    set_water: function(tile) {
        __map_tiles_set_water(tile)
    }
}
