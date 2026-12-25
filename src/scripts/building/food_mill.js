log_info("akhenaten: building food mill started")

function FoodMill(building_id) {
    this.id = building_id
}

FoodMill.prototype = Object.create(Building.prototype)
FoodMill.prototype.constructor = FoodMill

FoodMill.prototype.total_stored = function() { return __food_mill_get_total_stored(this.id) }
FoodMill.prototype.amount = function(resource) { return __food_mill_get_amount(this.id, resource) }
FoodMill.prototype.free_space = function() { return __food_mill_get_freespace(this.id) }
FoodMill.prototype.food_variety = function() { return __food_mill_food_variety(this.id) }
FoodMill.prototype.resource_state = function(resource) { return __food_mill_resource_state(this.id, resource) }
FoodMill.prototype.resource_max_accept = function(resource) { return __food_mill_resource_max_accept(this.id, resource) }
FoodMill.prototype.resource_max_get = function(resource) { return __food_mill_resource_max_get(this.id, resource) }
FoodMill.prototype.is_empty_all = function() { return __food_mill_is_empty_all(this.id) }
FoodMill.prototype.toggle_empty_all = function() { __food_mill_toggle_empty_all(this.id) }
FoodMill.prototype.accept_none = function() { __food_mill_accept_none(this.id) }
FoodMill.prototype.cycle_resource_state = function(resource) { __food_mill_cycle_resource_state(this.id, resource) }
FoodMill.prototype.increase_decrease_resource_state = function(resource, increase) {
    __food_mill_increase_decrease_resource_state(this.id, resource, increase)
}

city.get_food_mill = function(building_id) {
    if (!__building_is_food_mill(building_id)) {
        return null
    }
    return new FoodMill(building_id)
}
