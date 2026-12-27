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

    wall_building_type: function(tile) {
        return __map_wall_building_type(tile)
    }

    wall_material: function(tile) {
        return __map_wall_material(tile)
    }

    set_water: function(tile) {
        __map_tiles_set_water(tile)
    }

    set_canal: function(tile) {
        return __map_tiles_set_canal(tile)
    }

    basin_id: function(tile) {
        return __map_basin_id_at(tile)
    }

    basin_sealed: function(tile) {
        return __map_basin_is_sealed_at(tile)
    }

    // First sealed basin among 8 neighbors (corner crest only touches interior diagonally).
    basin_adjacent_id: function(tile) {
        return __map_basin_adjacent_id(tile)
    }
}
