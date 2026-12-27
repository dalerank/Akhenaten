module house_estate

require house

struct HouseEstate : House {
    function estate_config(var p : building_static_params) {
        self.house_config(p)
        p {
            city_sound = "house_posh"

            desirability { value = 5; step = 2; step_size = -1; radius = 6 }

            house_params {
                can_merge = false
                merge_before_evolve = false

                model {
                    water.every(2)
                    religion.every(3)
                    education.every(2)
                    food.every(1)
                    dentist.every(1)
                    courthouse.every(1)
                    health.every(2)
                    pottery.every(1)
                    linen.every(1)
                    jewelry.every(2)
                    beer.every(1)
                    crime_risk_base = (1, 1, 5, 5, 10)
                    food_storage_multiplier.every(6)
                }
            }
        }
    }
}

[building(type=house_modest_estate)]
struct HouseModestEstate : HouseEstate {
    function config(var p : building_static_params) {
        self.estate_config(p)
        self.villa_art(p, 35, 0)
        p {
            fire_risk = 2
            damage_risk = 6

            house_params {
                evolve_to = BuildingType.house_palatial_estate

                model {
                    devolve_desirability = (65, 67, 70, 70, 72)
                    evolve_desirability = (85, 87, 90, 90, 92)
                    entertainment = (65, 72, 80, 85, 90)
                    food_types.every(2)
                    food_consumption_percentage.every(66)
                    crime_risk = (0, 2, 4, 12, 18)
                    prosperity = (2000, 1900, 1600, 1600, 1500)
                    max_people.every(184)
                    tax_multiplier = (17, 16, 15, 15, 15)
                    malaria_risk = (-120, -120, -110, -90, -70)
                    disease_risk = (-120, -120, -110, -90, -70)
                }
            }
        }
    }
}

[building(type=house_palatial_estate)]
struct HousePalatialEstate : HouseEstate {
    function config(var p : building_static_params) {
        self.estate_config(p)
        self.villa_art(p, 35, 1)
        p {
            fire_risk = 1
            damage_risk = 7

            house_params {
                devolve_to = BuildingType.house_modest_estate

                model {
                    devolve_desirability = (80, 82, 85, 85, 87)
                    evolve_desirability.every(100)
                    entertainment = (75, 83, 90, 95, 100)
                    food_types = (2, 3, 3, 3, 3)
                    food_consumption_percentage.every(68)
                    crime_risk = (0, 1, 3, 10, 15)
                    prosperity = (2300, 2200, 1900, 1900, 1800)
                    max_people.every(200)
                    tax_multiplier = (18, 17, 16, 16, 15)
                    malaria_risk = (-120, -120, -120, -100, -80)
                    disease_risk = (-120, -120, -120, -100, -80)
                }
            }
        }
    }
}
