module house_shanty

require house

struct HouseShanty : House {
    function shanty_config(var p : building_static_params) {
        self.house_config(p)
        p {
            city_sound = "house_slum"

            desirability { value = -2; step = 1; step_size = 1 }
            crime { step = 1; step_size = -1; radius = 4 }

            house_params {
                can_merge = true
                merge_before_evolve = true

                model {
                    entertainment.every(0)
                    education.every(0)
                    dentist.every(0)
                    courthouse.every(0)
                    health.every(0)
                    pottery.every(0)
                    linen.every(0)
                    jewelry.every(0)
                    beer.every(0)
                    food_storage_multiplier.every(4)
                }
            }
        }
    }
}

[building(type=house_crude_hut)]
struct HouseCrudeHut : HouseShanty {
    function config(var p : building_static_params) {
        self.shanty_config(p)
        self.plot_art(p, 26, 0)
        p {
            cost = (5, 10, 20, 40, 50)
            laborers = 0
            fire_risk = 3
            damage_risk = 0

            meta { text_id = 65535; help_link = "message_housing_and_desirability" }
            desirability { radius = 3 }
            crime { value = 5 }
            planner_update_rule { is_draggable = true }

            animations {
                Anim preview { pack = Pack.general; id = 36 }
                Anim base { pack = Pack.general; id = 36 }
            }

            house_params {
                evolve_to = BuildingType.house_sturdy_hut
                skip_devolve_delay = true

                model {
                    devolve_desirability.every(-99)
                    evolve_desirability.every(-10)
                    water.every(0)
                    religion.every(0)
                    food.every(0)
                    food_types.every(0)
                    food_consumption_percentage.every(30)
                    crime_risk = (0, 20, 30, 40, 50)
                    crime_risk_base = (1, 22, 25, 35, 35)
                    prosperity = (15, 10, 5, 5, 5)
                    max_people.every(5)
                    tax_multiplier = (2, 1, 1, 1, 1)
                    malaria_risk = (-120, 40, 50, 60, 70)
                    disease_risk = (-120, 30, 40, 60, 70)
                }
            }
        }
    }
}

[building(type=house_sturdy_hut)]
struct HouseSturdyHut : HouseShanty {
    function config(var p : building_static_params) {
        self.shanty_config(p)
        self.plot_art(p, 26, 2)
        p {
            fire_risk = 3
            damage_risk = 0

            desirability { radius = 3 }
            crime { value = 4 }

            house_params {
                evolve_to = BuildingType.house_meager_shanty
                devolve_to = BuildingType.house_crude_hut

                model {
                    devolve_desirability.every(-12)
                    evolve_desirability = (-7, -6, -5, -5, -5)
                    water.every(1)
                    religion.every(0)
                    food.every(0)
                    food_types.every(0)
                    food_consumption_percentage.every(32)
                    crime_risk = (0, 19, 27, 36, 45)
                    crime_risk_base = (1, 22, 25, 35, 35)
                    prosperity = (20, 15, 10, 10, 10)
                    max_people.every(7)
                    tax_multiplier = (2, 1, 1, 1, 1)
                    malaria_risk = (-120, 30, 40, 50, 70)
                    disease_risk = (-120, 20, 30, 50, 60)
                }
            }
        }
    }
}

[building(type=house_meager_shanty)]
struct HouseMeagerShanty : HouseShanty {
    function config(var p : building_static_params) {
        self.shanty_config(p)
        self.plot_art(p, 27, 0)
        p {
            fire_risk = 20
            damage_risk = 0

            desirability { radius = 2 }
            crime { value = 3 }

            house_params {
                evolve_to = BuildingType.house_common_shanty
                devolve_to = BuildingType.house_sturdy_hut

                model {
                    devolve_desirability = (-9, -8, -7, -7, -7)
                    evolve_desirability = (-2, -1, 0, 0, 0)
                    water.every(1)
                    religion.every(0)
                    food.every(1)
                    food_types.every(1)
                    food_consumption_percentage.every(34)
                    crime_risk = (0, 18, 24, 32, 40)
                    crime_risk_base = (1, 20, 22, 30, 30)
                    prosperity = (25, 20, 15, 15, 15)
                    max_people.every(9)
                    tax_multiplier = (3, 2, 1, 1, 1)
                    malaria_risk = (-120, 20, 40, 50, 60)
                    disease_risk = (-120, 10, 20, 40, 60)
                }
            }
        }
    }
}

[building(type=house_common_shanty)]
struct HouseCommonShanty : HouseShanty {
    function config(var p : building_static_params) {
        self.shanty_config(p)
        self.plot_art(p, 27, 2)
        p {
            fire_risk = 4
            damage_risk = 0

            desirability { radius = 2 }
            crime { value = 2 }

            house_params {
                evolve_to = BuildingType.house_rough_cottage
                devolve_to = BuildingType.house_meager_shanty

                model {
                    devolve_desirability = (-4, -3, -2, -2, -2)
                    evolve_desirability = (2, 3, 4, 4, 4)
                    water.every(1)
                    religion.every(1)
                    food.every(1)
                    food_types.every(1)
                    food_consumption_percentage.every(36)
                    crime_risk = (0, 17, 21, 28, 35)
                    crime_risk_base = (1, 20, 22, 30, 30)
                    prosperity = (30, 25, 20, 20, 20)
                    max_people.every(11)
                    tax_multiplier = (3, 2, 1, 1, 1)
                    malaria_risk = (-120, 20, 30, 50, 60)
                    disease_risk = (-120, 8, 10, 30, 50)
                }
            }
        }
    }
}
