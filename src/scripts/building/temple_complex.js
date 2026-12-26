log_info("akhenaten: building temple complex started")

var TEMPLE_COMPLEX_UPGRADE_ALTAR = 1
var TEMPLE_COMPLEX_UPGRADE_ORACLE = 2

function TempleComplex(building_id) {
    this.id = building_id
}

TempleComplex.prototype = Object.create(Building.prototype)
TempleComplex.prototype.constructor = TempleComplex

TempleComplex.property.temple_complex_upgrades = { }

TempleComplex.prototype.has_upgrade = function(upgrade) {
    return (this.temple_complex_upgrades & upgrade) != 0
}
