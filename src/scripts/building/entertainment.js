log_info("akhenaten: building entertainment started")

// prototype for entertainment buildings
function EntertainmentBuilding(building_id) {
  this.id = building_id
}

EntertainmentBuilding.prototype = Object.create(Building.prototype)
EntertainmentBuilding.prototype.constructor = EntertainmentBuilding

EntertainmentBuilding.prototype.__property_getter = function(property) {
  return __entertainment_building_get_property(this.id, property)
}

EntertainmentBuilding.property.num_shows = { }
EntertainmentBuilding.property.juggler_visited = { }
EntertainmentBuilding.property.musician_visited = { }
EntertainmentBuilding.property.dancer_visited = { }
EntertainmentBuilding.property.play_index = { }
EntertainmentBuilding.property.spawned_entertainer_days = { }
EntertainmentBuilding.property.booth_corner_grid_offset = { }
EntertainmentBuilding.property.latched_venue_main_grid_offset = { }
EntertainmentBuilding.property.latched_venue_add_grid_offset = { }
EntertainmentBuilding.property.conservatory_help = { }
EntertainmentBuilding.property.consume_material_id = { }

// end prototype for entertainment buildings
