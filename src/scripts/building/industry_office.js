log_info("akhenaten: building industry office started")

function IndustryOffice(building_id) {
  this.id = building_id
}

IndustryOffice.prototype = Object.create(Building.prototype)
IndustryOffice.prototype.constructor = IndustryOffice

IndustryOffice.prototype.is_management_active = function() {
  return __das_call("industry_office_is_active", this.id)
}

IndustryOffice.prototype.managed_ids = function() {
  var ids = []
  var count = this.managed_count()
  for (var i = 0; i < count; i++) {
    ids.push(__das_call("managed_industry_id", this.id, i))
  }
  return ids
}

IndustryOffice.prototype.managed_count = function() {
  return __das_call("managed_industry_count", this.id)
}

IndustryOffice.prototype.mothball_all = function() {
  return __das_call("mothball_managed_industry", this.id, true)
}

IndustryOffice.prototype.unmothball_all = function() {
  return __das_call("mothball_managed_industry", this.id, false)
}

city.get_industry_office = function(building_id) {
  var b = city.get_building(building_id)
  if (!b || b.type != BUILDING_INDUSTRY_OFFICE) {
    return null
  }
  return new IndustryOffice(building_id)
}
