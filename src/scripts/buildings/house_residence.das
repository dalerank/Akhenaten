module house_residence

require house

struct HouseResidence : House {
    function residence_config(var p : building_static_params) {
        self.house_config(p)
        p {
            house_params {
                can_merge = true
                merge_before_evolve = false

                model {
                    water.every(2)
                    education.every(1)
                    food.every(1)
                    courthouse.every(1)
                    health.every(1)
                    pottery.every(1)
                    jewelry.every(0)
                    beer.every(1)
                    food_storage_multiplier.every(6)
                }
            }
        }
    }
}

[building(type=house_common_residence)]
struct HouseCommonResidence : HouseResidence {
    function config(var p : building_static_params) {
        self.residence_config(p)
        self.plot_art(p, 31, 0)
        p {
            fire_risk = 4
            damage_risk = 0
            city_sound = "house_medium"

            desirability { value = 0; step = 0; step_size = 0; radius = 0 }

            house_params {
                evolve_to = BuildingType.house_spacious_residence

                model {
                    devolve_desirability = (26, 27, 29, 29, 30)
                    evolve_desirability = (37, 38, 40, 40, 41)
                    entertainment = (20, 25, 30, 35, 40)
                    religion.every(1)
                    dentist.every(0)
                    food_types.every(1)
                    food_consumption_percentage.every(50)
                    linen.every(0)
                    crime_risk = (0, 10, 13, 19, 25)
                    crime_risk_base = (1, 8, 12, 15, 20)
                    prosperity = (80, 70, 60, 60, 60)
                    max_people.every(80)
                    tax_multiplier = (5, 4, 3, 3, 3)
                    malaria_risk = (-120, -40, -30, -10, 0)
                    disease_risk = (-120, -40, -30, -10, 0)
                }
            }
        }
    }
}

[building(type=house_spacious_residence)]
struct HouseSpaciousResidence : HouseResidence {
    function config(var p : building_static_params) {
        self.residence_config(p)
        self.plot_art(p, 31, 2)
        p {
            fire_risk = 4
            damage_risk = 0
            city_sound = "house_medium"

            desirability { value = 0; step = 0; step_size = 0; radius = 0 }

            house_params {
                evolve_to = BuildingType.house_elegant_residence
                devolve_to = BuildingType.house_common_residence

                model {
                    devolve_desirability = (33, 34, 36, 36, 37)
                    evolve_desirability = (45, 46, 48, 48, 50)
                    entertainment = (25, 30, 35, 40, 45)
                    religion.every(1)
                    dentist.every(1)
                    food_types.every(2)
                    food_consumption_percentage.every(52)
                    linen.every(0)
                    crime_risk = (0, 9, 13, 19, 25)
                    crime_risk_base = (1, 8, 12, 15, 20)
                    prosperity = (90, 80, 70, 70, 65)
                    max_people.every(84)
                    tax_multiplier = (5, 4, 3, 3, 3)
                    malaria_risk = (-120, -50, -40, -20, 0)
                    disease_risk = (-120, -50, -40, -20, 0)
                }
            }
        }
    }
}

[building(type=house_elegant_residence)]
struct HouseElegantResidence : HouseResidence {
    function config(var p : building_static_params) {
        self.residence_config(p)
        self.plot_art(p, 32, 0)
        p {
            fire_risk = 3
            damage_risk = 0
            city_sound = "house_good"

            desirability { value = 1; step = 2; step_size = -1; radius = 2 }

            house_params {
                evolve_to = BuildingType.house_fancy_residence
                devolve_to = BuildingType.house_spacious_residence

                model {
                    devolve_desirability = (40, 41, 43, 43, 45)
                    evolve_desirability = (50, 51, 53, 53, 55)
                    entertainment = (30, 35, 40, 45, 50)
                    religion.every(1)
                    dentist.every(1)
                    food_types.every(2)
                    food_consumption_percentage.every(54)
                    linen.every(1)
                    crime_risk = (0, 8, 11, 17, 23)
                    crime_risk_base = (1, 5, 8, 10, 15)
                    prosperity = (100, 90, 80, 75, 70)
                    max_people.every(88)
                    tax_multiplier = (6, 5, 4, 4, 3)
                    malaria_risk = (-120, -60, -50, -30, -10)
                    disease_risk = (-120, -60, -50, -30, -10)
                }
            }
        }
    }
}

[building(type=house_fancy_residence)]
struct HouseFancyResidence : HouseResidence {
    function config(var p : building_static_params) {
        self.residence_config(p)
        self.plot_art(p, 32, 2)
        p {
            fire_risk = 3
            damage_risk = 0
            city_sound = "house_good"

            desirability { value = 2; step = 1; step_size = -1; radius = 2 }

            house_params {
                devolve_to = BuildingType.house_elegant_residence

                model {
                    devolve_desirability = (45, 46, 48, 48, 50)
                    evolve_desirability = (55, 56, 58, 58, 60)
                    entertainment = (35, 40, 45, 50, 55)
                    religion.every(2)
                    dentist.every(1)
                    food_types.every(2)
                    food_consumption_percentage.every(56)
                    linen.every(1)
                    crime_risk = (0, 7, 11, 17, 23)
                    crime_risk_base = (1, 5, 8, 10, 15)
                    prosperity = (120, 100, 90, 80, 75)
                    max_people.every(92)
                    tax_multiplier = (6, 5, 4, 4, 4)
                    malaria_risk = (-120, -70, -60, -40, -20)
                    disease_risk = (-120, -70, -60, -40, -20)
                }
            }
        }
    }
}
