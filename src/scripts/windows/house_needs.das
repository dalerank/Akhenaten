module house_needs

require building_info_window

struct HouseNeeds {
    b : Building const?
    house : HouseData const?

    function good(slot : int) : int {
        return b.house_good(slot)
    }

    function food_types() : int {
        var count = 0
        for (slot in 0..8) {
            count += b.house_food(slot) > 0 ? 1 : 0
        }
        return count
    }

    function entertainment(prefix : string; need : int) : string {
        let grade = (
            house.entertainment == 0 ? 0
            : need < 10 ? 1
            : need < 25 ? 2
            : need < 50 ? 3
            : need < 80 ? 4
            : 5
        )
        if (prefix == "lost") {
            return fixed_array("#no_entertainment_to_be_found", "#any_entertainment_in_location",
                "#too_little_entertainment_in_location", "#some_entertainment_found_location",
                "#good_entertainment_found_location", "#excellent_entertainment_found_location")[grade]
        }
        return fixed_array("#cannot_evolve_no_entertainment", "#cannot_evolve_hardly_any_entertainment",
            "#cannot_evolve_too_little_entertainment", "#cannot_evolve_some_entertainment",
            "#cannot_evolve_good_entertainment", "#cannot_evolve_excellent_entertainment")[grade]
    }

    function lost(need : model_house) : string {
        if ((need.water.get() == 1 && b.has_water_access == 0 && b.has_well_access == 0)) {
            return "#lacks_access_primitive_water"
        }
        if (need.water.get() == 2 && (b.has_water_access == 0 || house.water_supply == 0)) {
            return "#not_visited_by_water_carrier"
        }
        if (b.current_desirability <= need.devolve_desirability.get()) {
            return "#house_low_desirabilty"
        }
        if (house.entertainment < need.entertainment.get()) {
            return self.entertainment("lost", need.entertainment.get())
        }
        let foods = need.food_types.get()
        if (self.food_types() < foods) {
            return fixed_array("empty", "#one_food_type_need", "#two_food_types_need", "#three_food_types_need")[foods]
        }
        let goods = need.pottery.get() + need.linen.get() + need.jewelry.get() + need.beer.get()
        if (foods + goods > 0 && house.bazaar_access == 0) {
            return "#no_bazaar_access"
        }
        let education = need.education.get()
        if (house.education < education) {
            if (education == 1) {
                return "#lost_basic_educational_facilities"
            }
            if (education == 2 && house.school > 0) {
                return "#lost_access_to_scribal_school"
            }
            if (education == 2 && house.library > 0) {
                return "#lost_access_to_library"
            }
            if (education == 3) {
                return "#lost_access_to_higher_education"
            }
        }
        if (house.magistrate < need.courthouse.get()) {
            return "#no_access_to_magistrates"
        }
        if (self.good(0) < need.pottery.get()) {
            return "#run_out_of_pottery"
        }
        let gods = need.religion.get()
        if (house.num_gods < gods && gods <= 3) {
            return fixed_array("", "#lost_all_access_to_local_religious", "#access_to_one_local_religious",
                "#access_to_two_local_religious")[gods]
        }
        if (house.dentist < need.dentist.get()) {
            return "#lost_dentist_access"
        }
        let health = need.health.get()
        if (house.health < health) {
            return (
                health == 1 ? "#no_access_to_physician"
                : house.mortuary > 0 ? "#no_access_to_mortuary"
                : "#hard_access_to_physician"
            )
        }
        return (
            self.good(2) < need.linen.get() ? "#run_out_of_linen"
            : self.good(3) < need.beer.get() ? "#run_out_of_beer"
            : self.good(1) < need.jewelry.get() ? "#run_out_of_jewelry"
            : need.jewelry.get() >= 2 && city_resource_luxury_goods_kinds() < 2 ? "#run_out_of_second_luxury"
            : ""
        )
    }

    function missing(need : model_house; evolve_desirability : int; ugly_neighbour : int) : string {
        if (need.water.get() == 1 && b.has_water_access == 0 && b.has_well_access == 0) {
            return "#cannot_evolve_most_primitive_water_source"
        }
        if (need.water.get() == 2 && b.has_water_access == 0) {
            return "#cannot_evolve_access_to_water_carrier"
        }
        if (b.current_desirability < evolve_desirability) {
            return ugly_neighbour > 0 ? "" : "#cannot_evolve_cause_low_desirability"
        }
        if (house.entertainment < need.entertainment.get()) {
            return self.entertainment("next", need.entertainment.get())
        }
        let foods = need.food_types.get()
        if (self.food_types() < foods && foods <= 3) {
            return fixed_array("", "#cannot_evolve_needs_supply_food", "#cannot_evolve_needs_second_type_food",
                "#cannot_evolve_needs_third_type_food")[foods]
        }
        if (int(need.fancy_bazaar) != 0 && house.fancy_bazaar_access == 0) {
            return "#cannot_evolve_needs_access_bazaar"
        }
        let education = need.education.get()
        if (house.education < education) {
            if (education == 1) {
                return "#cannot_evolve_needs_basic_education"
            }
            if (education == 2 && house.school > 0) {
                return "#cannot_evolve_needs_school_education"
            }
            if (education == 2 && house.library > 0) {
                return "#cannot_evolve_needs_library_education"
            }
        }
        if (house.magistrate < need.courthouse.get()) {
            return "#cannot_evolve_needs_magistrate"
        }
        if (self.good(0) < need.pottery.get()) {
            return "#cannot_evolve_needs_pottery"
        }
        let gods = need.religion.get()
        if (house.num_gods < gods && gods <= 3) {
            return fixed_array("", "#cannot_evolve_needs_religious", "#cannot_evolve_needs_religious_two_gods",
                "#cannot_evolve_needs_religious_three_gods")[gods]
        }
        if (house.dentist < need.dentist.get()) {
            return "#cannot_evolve_needs_dentist"
        }
        let health = need.health.get()
        if (house.health < health) {
            return (
                health == 1 ? "#cannot_evolve_needs_physician"
                : house.dentist > 0 ? "#cannot_evolve_needs_mortuary_has_physician"
                : "#cannot_evolve_needs_physician_mortuary_has"
            )
        }
        return (
            self.good(2) < need.linen.get() ? "#cannot_evolve_needs_linen"
            : self.good(1) < need.jewelry.get() ? "#cannot_evolve_needs_jewlery"
            : need.jewelry.get() >= 2 && city_resource_luxury_goods_kinds() < 2 ? "#cannot_evolve_needs_second_luxury"
            : self.good(3) < need.beer.get() ? "#cannot_evolve_needs_beer"
            : house.no_space_to_expand == 1 ? "#house_upgrade_nospace"
            : "#house_upgrade_inprogress"
        )
    }

    function ugly_neighbour() : int {
        if (b.house_level == 0) {
            return 0
        }
        let area = b.tile.tiles_around(1, 6)
        var worst = 0
        var worst_id = 0
        for (y in area.y..area.w + 1) {
            for (x in area.x..area.z + 1) {
                let other & = get_building(building_at(x, y))
                let effect = self.effect_of(other, max(abs(x - b.tile.x), abs(y - b.tile.y)))
                if (effect < worst) {
                    worst = effect
                    worst_id = int(other.id)
                }
            }
        }
        return worst_id
    }

    function effect_of(other : Building; distance : int) : int {
        if (!other.valid || other.id == b.id || distance > other.influence_radius) {
            return 0
        }
        if (other.is_house && int(other.building_type) >= int(b.building_type)) {
            return 0
        }
        let effect = other.influence_value
        return effect < 0 ? effect + max(distance - 2, 0) * other.influence_step : 0
    }
}

function evolve_reason(b : Building) : string {
    var needs = HouseNeeds(b = unsafe(addr(b)), house = b.house)
    let level = b.house_level
    let lost = needs.lost(house_model(level))
    if (!empty(lost)) {
        return lost
    }
    if (level >= 19) {
        return "#dwellers_palace_are_pinnacle"
    }
    let neighbour = needs.ugly_neighbour()
    let missing = needs.missing(house_model(level + 1), house_model(level).evolve_desirability.get(), neighbour)
    if (!empty(missing)) {
        return missing
    }
    return "{loc(127, 102)} @Y{loc(41, int(get_building(neighbour).building_type))}&) {loc(127, 103)}"
}
