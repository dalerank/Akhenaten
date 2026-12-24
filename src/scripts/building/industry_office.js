log_info("akhenaten: building industry office started")

function IndustryOffice(building_id) {
  this.id = building_id
}

IndustryOffice.prototype = Object.create(Building.prototype)
IndustryOffice.prototype.constructor = IndustryOffice

IndustryOffice.prototype.is_management_active = function() {
  return __building_industry_office_is_active(this.id)
}

IndustryOffice.prototype.managed_ids = function() {
  return __building_industry_office_managed_ids(this.id)
}

IndustryOffice.prototype.managed_count = function() {
  var ids = this.managed_ids()
  return ids ? ids.length : 0
}

IndustryOffice.prototype.mothball_all = function() {
  return __building_industry_office_mothball_all(this.id, true)
}

IndustryOffice.prototype.unmothball_all = function() {
  return __building_industry_office_mothball_all(this.id, false)
}

city.get_industry_office = function(building_id) {
  var b = city.get_building(building_id)
  if (!b || b.type != BUILDING_INDUSTRY_OFFICE) {
    return null
  }
  return new IndustryOffice(building_id)
}

[es=event_player_industry_office_mothball_all]
function building_industry_office_on_player_mothball_all(ev) {
    var office = city.get_industry_office(ev.bid)
    if (ev.mothball) {
        office.mothball_all()
    } else {
        office.unmothball_all()
    }
}
