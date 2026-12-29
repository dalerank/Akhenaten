module house_cottage

require house

struct HouseCottage : House {
    function cottage_config(var p : building_static_params) {
        self.house_config(p)
        p {
            city_sound = "house_poor"

            desirability { step = 1; step_size = 1 }

            house_params {
                can_merge = true
                merge_before_evolve = true

                model {
                    water.every(2)
                    religion.every(1)
                    education.every(0)
                    food.every(1)
                    dentist.every(0)
                    courthouse.every(0)
                    food_types.every(1)
                    linen.every(0)
                    jewelry.every(0)
                    beer.every(0)
                    food_storage_multiplier.every(5)
                }
            }
        }
    }
}

[building(type=house_rough_cottage)]
struct HouseRoughCottage : HouseCottage {
    function config(var p : building_static_params) {
        self.cottage_config(p)
        self.plot_art(p, 28, 0)
        p {
            fire_risk = 5
            damage_risk = 0

            desirability { value = -2; radius = 2 }
            crime { value = 1; step = 1; step_size = -1; radius = 4 }

            house_params {
                evolve_to = BuildingType.house_ordinary_cottage
                devolve_to = BuildingType.house_common_shanty

                variants_merged_inside {
                    Anim _1 { pack = Pack.custom_house; offset = 3 }
                }

                model {
                    devolve_desirability = (0, 1, 2, 2, 2)
                    evolve_desirability = (6, 7, 8, 8, 9)
                    entertainment.every(0)
                    health.every(0)
                    food_consumption_percentage.every(38)
                    pottery.every(0)
                    crime_risk = (0, 16, 19, 26, 32)
                    crime_risk_base = (1, 17, 20, 30, 30)
                    prosperity = (35, 30, 25, 25, 25)
                    max_people.every(13)
                    tax_multiplier = (3, 2, 2, 2, 1)
                    malaria_risk = (-120, 10, 0, 20, 30)
                    disease_risk = (-120, 5, 5, 20, 40)
                }
            }
        }
    }
}

[building(type=house_ordinary_cottage)]
struct HouseOrdinaryCottage : HouseCottage {
    function config(var p : building_static_params) {
        self.cottage_config(p)
        self.plot_art(p, 28, 2)
        p {
            fire_risk = 4
            damage_risk = 0

            desirability { value = -2; radius = 2 }
            crime { value = 0; step = 1; step_size = -1; radius = 4 }

            house_params {
                evolve_to = BuildingType.house_modest_homestead
                devolve_to = BuildingType.house_rough_cottage

                model {
                    devolve_desirability = (4, 6, 6, 6, 7)
                    evolve_desirability = (10, 11, 12, 12, 13)
                    entertainment.every(10)
                    health.every(0)
                    food_consumption_percentage.every(40)
                    pottery.every(0)
                    crime_risk = (0, 15, 19, 26, 32)
                    crime_risk_base = (1, 17, 20, 30, 30)
                    prosperity = (40, 35, 30, 30, 30)
                    max_people.every(15)
                    tax_multiplier = (3, 2, 2, 2, 2)
                    malaria_risk = (-120, 5, 0, 20, 30)
                    disease_risk = (-120, 3, 0, 10, 30)
                }
            }
        }
    }
}

[building(type=house_modest_homestead)]
struct HouseModestHomestead : HouseCottage {
    function config(var p : building_static_params) {
        self.cottage_config(p)
        self.plot_art(p, 29, 0)
        p {
            fire_risk = 4
            damage_risk = 0

            desirability { value = -1; radius = 1 }

            house_params {
                evolve_to = BuildingType.house_spacious_homestead
                devolve_to = BuildingType.house_ordinary_cottage

                variants {
                    Anim _0 { pack = Pack.general; id = 29 }
                    Anim _1 { pack = Pack.general; id = 29; offset = 1 }
                    Anim _2 { pack = Pack.custom_house }
                    Anim _3 { pack = Pack.custom_house; offset = 1 }
                    Anim _4 { pack = Pack.custom_house; offset = 2 }
                }

                model {
                    devolve_desirability = (8, 9, 10, 10, 11)
                    evolve_desirability = (14, 15, 16, 16, 17)
                    entertainment = (12, 13, 13, 15, 20)
                    health.every(0)
                    food_consumption_percentage.every(42)
                    pottery.every(1)
                    crime_risk = (0, 14, 17, 23, 29)
                    crime_risk_base = (1, 15, 17, 25, 25)
                    prosperity = (45, 40, 35, 35, 35)
                    max_people.every(16)
                    tax_multiplier = (4, 3, 2, 2, 2)
                    malaria_risk = (-120, 0, 0, 20, 20)
                    disease_risk = (-120, 0, 0, 10, 20)
                }
            }
        }
    }
}

[building(type=house_spacious_homestead)]
struct HouseSpaciousHomestead : HouseCottage {
    function config(var p : building_static_params) {
        self.cottage_config(p)
        self.plot_art(p, 29, 2)
        p {
            fire_risk = 4
            damage_risk = 0

            desirability { value = -1; radius = 1 }

            house_params {
                evolve_to = BuildingType.house_modest_apartment
                devolve_to = BuildingType.house_modest_homestead

                model {
                    devolve_desirability = (12, 13, 14, 14, 15)
                    evolve_desirability = (18, 19, 20, 20, 21)
                    entertainment = (14, 15, 16, 20, 25)
                    health.every(1)
                    food_consumption_percentage.every(44)
                    pottery.every(1)
                    crime_risk = (0, 13, 17, 23, 29)
                    crime_risk_base = (1, 15, 17, 25, 25)
                    prosperity = (55, 50, 45, 45, 45)
                    max_people.every(17)
                    tax_multiplier = (4, 3, 2, 2, 2)
                    malaria_risk = (-120, -10, 0, 0, 20)
                    disease_risk = (-120, -10, 0, 0, 10)
                }
            }
        }
    }
}
