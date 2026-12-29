module house_apartment

require house

struct HouseApartment : House {
    function apartment_config(var p : building_static_params) {
        self.house_config(p)
        p {
            fire_risk = 4
            damage_risk = 0
            city_sound = "house_medium"

            desirability { value = 0; step = 0; step_size = 0; radius = 0 }

            house_params {
                can_merge = true
                merge_before_evolve = true

                model {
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
                    crime_risk_base = (1, 12, 15, 20, 20)
                    tax_multiplier = (4, 3, 3, 3, 2)
                    food_storage_multiplier.every(5)
                }
            }
        }
    }
}

[building(type=house_modest_apartment)]
struct HouseModestApartment : HouseApartment {
    function config(var p : building_static_params) {
        self.apartment_config(p)
        self.plot_art(p, 30, 0)
        p {
            house_params {
                evolve_to = BuildingType.house_spacious_apartment
                devolve_to = BuildingType.house_spacious_homestead

                model {
                    devolve_desirability = (16, 17, 18, 18, 19)
                    evolve_desirability = (22, 23, 25, 25, 26)
                    entertainment = (16, 18, 20, 25, 30)
                    courthouse.every(0)
                    food_consumption_percentage.every(46)
                    crime_risk = (0, 12, 15, 21, 27)
                    prosperity = (60, 55, 50, 50, 50)
                    max_people.every(18)
                    malaria_risk = (-120, -20, -10, 0, 10)
                    disease_risk = (-120, -20, -10, 0, 10)
                }
            }
        }
    }
}

[building(type=house_spacious_apartment)]
struct HouseSpaciousApartment : HouseApartment {
    function config(var p : building_static_params) {
        self.apartment_config(p)
        self.plot_art(p, 30, 2)
        p {
            house_params {
                devolve_to = BuildingType.house_modest_apartment

                model {
                    devolve_desirability = (19, 20, 22, 22, 23)
                    evolve_desirability = (29, 30, 32, 32, 33)
                    entertainment = (18, 22, 25, 30, 35)
                    courthouse.every(1)
                    food_consumption_percentage.every(48)
                    crime_risk = (0, 11, 15, 21, 27)
                    prosperity = (70, 60, 55, 55, 55)
                    max_people.every(19)
                    malaria_risk = (-120, -30, -20, 0, 10)
                    disease_risk = (-120, -30, -20, 0, 0)
                }
            }
        }
    }
}
