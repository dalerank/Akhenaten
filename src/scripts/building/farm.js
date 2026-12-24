log_info("akhenaten: building farm started")

// prototype for farm buildings

function Farm(building_id) {
  this.id = building_id
}

Farm.prototype = Object.create(Building.prototype)
Farm.prototype.constructor = Farm

Farm.property.is_floodplain = { }

Farm.prototype.requested_workers = function() {
  return __farm_requested_workers(this.id)
}

function building_farm_next_harvest_month(bid) {
  return __building_farm_next_harvest_month(bid)
}
