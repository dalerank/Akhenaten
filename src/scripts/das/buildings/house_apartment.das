module house_apartment

require house

struct HouseApartment : House {
    function apartment_config(var p : building_static_params) {
        self.house_config(p)
        with (p) {
            desirability.value.set(0)
            desirability.step.set(0)
            desirability.step_size.set(0)
            desirability.radius.set(0)
            fire_risk.set(4)
            damage_risk.set(5)
            city_sound = "house_medium"
        }
        with (p.house_params()) {
            can_merge = true
            merge_before_evolve = true
        }
        with (p.house_params().model) {
            water.every(2)
            religion.every(1)
            education.every(0)
            food.every(1)
            dentist.every(0)
            health.every(1)
            food_types.every(1)
            pottery.every(1)
            linen.every(0)
            jewelry.every(0)
            beer.every(1)
            crime_risk_base.set(1, 12, 15, 20, 20)
            tax_multiplier.set(4, 3, 3, 3, 2)
            food_storage_multiplier.every(5)
        }
    }
}

[building(type=house_modest_apartment)]
struct HouseModestApartment : HouseApartment {
    function config(var p : building_static_params) {
        self.apartment_config(p)
        self.plot_art(p, 30, 0)
        with (p) {
        }
        with (p.house_params()) {
            evolve_to = BuildingType.house_spacious_apartment
            devolve_to = BuildingType.house_spacious_homestead
        }
        with (p.house_params().model) {
            devolve_desirability.set(16, 17, 18, 18, 19)
            evolve_desirability.set(22, 23, 25, 25, 26)
            entertainment.set(16, 18, 20, 25, 30)
            courthouse.every(0)
            food_consumption_percentage.every(46)
            crime_risk.set(0, 12, 15, 21, 27)
            prosperity.set(60, 55, 50, 50, 50)
            max_people.every(18)
            malaria_risk.set(-120, -20, -10, 0, 10)
            disease_risk.set(-120, -20, -10, 0, 10)
        }
    }
}

[building(type=house_spacious_apartment)]
struct HouseSpaciousApartment : HouseApartment {
    function config(var p : building_static_params) {
        self.apartment_config(p)
        self.plot_art(p, 30, 2)
        with (p) {
        }
        with (p.house_params()) {
            devolve_to = BuildingType.house_modest_apartment
        }
        with (p.house_params().model) {
            devolve_desirability.set(19, 20, 22, 22, 23)
            evolve_desirability.set(29, 30, 32, 32, 33)
            entertainment.set(18, 22, 25, 30, 35)
            courthouse.every(1)
            food_consumption_percentage.every(48)
            crime_risk.set(0, 11, 15, 21, 27)
            prosperity.set(70, 60, 55, 55, 55)
            max_people.every(19)
            malaria_risk.set(-120, -30, -20, 0, 10)
            disease_risk.set(-120, -30, -20, 0, 0)
        }
    }
}
