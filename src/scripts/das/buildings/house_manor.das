module house_manor

require house

struct HouseManor : House {
    function manor_config(var p : building_static_params) {
        self.house_config(p)
        with (p) {
            desirability.step_size.set(-1)
            fire_risk.set(2)
            damage_risk.set(6)
        }
        with (p.house_params()) {
            can_merge = false
            merge_before_evolve = false
        }
        with (p.house_params().model) {
            water.every(2)
            food.every(1)
            dentist.every(1)
            courthouse.every(1)
            food_types.every(2)
            pottery.every(1)
            linen.every(1)
            jewelry.every(1)
            beer.every(1)
            food_storage_multiplier.every(6)
        }
    }
}

[building(type=house_common_manor)]
struct HouseCommonManor : HouseManor {
    function config(var p : building_static_params) {
        self.manor_config(p)
        self.villa_art(p, 33, 0)
        with (p) {
            desirability.value.set(3)
            desirability.step.set(1)
            desirability.radius.set(3)
            city_sound = "house_good"
        }
        with (p.house_params()) {
            evolve_to = BuildingType.house_spacious_manor
        }
        with (p.house_params().model) {
            devolve_desirability.set(47, 48, 50, 50, 52)
            evolve_desirability.set(60, 61, 63, 63, 65)
            entertainment.set(40, 45, 50, 55, 60)
            religion.every(2)
            education.every(1)
            health.every(1)
            food_consumption_percentage.every(58)
            crime_risk.set(0, 6, 8, 15, 21)
            crime_risk_base.set(1, 5, 8, 10, 15)
            prosperity.set(650, 600, 500, 450, 450)
            max_people.every(100)
            tax_multiplier.set(13, 12, 10, 10, 11)
            malaria_risk.set(-120, -80, -70, -50, -30)
            disease_risk.set(-120, -80, -70, -50, -30)
        }
    }
}

[building(type=house_spacious_manor)]
struct HouseSpaciousManor : HouseManor {
    function config(var p : building_static_params) {
        self.manor_config(p)
        self.villa_art(p, 33, 1)
        with (p) {
            desirability.value.set(3)
            desirability.step.set(1)
            desirability.radius.set(3)
            city_sound = "house_good"
        }
        with (p.house_params()) {
            evolve_to = BuildingType.house_elegant_manor
            devolve_to = BuildingType.house_common_manor
        }
        with (p.house_params().model) {
            devolve_desirability.set(50, 51, 53, 53, 55)
            evolve_desirability.set(64, 66, 68, 68, 70)
            entertainment.set(45, 50, 55, 60, 65)
            religion.every(2)
            education.every(1)
            health.every(2)
            food_consumption_percentage.every(60)
            crime_risk.set(0, 5, 8, 15, 21)
            crime_risk_base.set(1, 5, 8, 10, 15)
            prosperity.set(750, 700, 600, 600, 550)
            max_people.every(108)
            tax_multiplier.set(14, 13, 11, 10, 11)
            malaria_risk.set(-120, -90, -80, -60, -40)
            disease_risk.set(-120, -90, -80, -60, -40)
        }
    }
}

[building(type=house_elegant_manor)]
struct HouseElegantManor : HouseManor {
    function config(var p : building_static_params) {
        self.manor_config(p)
        self.villa_art(p, 34, 0)
        with (p) {
            desirability.value.set(4)
            desirability.step.set(2)
            desirability.radius.set(6)
            city_sound = "house_good"
        }
        with (p.house_params()) {
            evolve_to = BuildingType.house_stately_manor
            devolve_to = BuildingType.house_spacious_manor
        }
        with (p.house_params().model) {
            devolve_desirability.set(55, 57, 60, 60, 62)
            evolve_desirability.set(70, 72, 74, 74, 76)
            entertainment.set(50, 55, 60, 65, 70)
            religion.set(3, 2, 3, 3, 3)
            education.every(2)
            health.every(2)
            food_consumption_percentage.every(62)
            crime_risk.set(0, 4, 8, 13, 19)
            crime_risk_base.set(1, 1, 5, 5, 10)
            prosperity.set(850, 800, 700, 700, 650)
            max_people.every(116)
            tax_multiplier.set(15, 14, 12, 12, 12)
            malaria_risk.set(-120, -100, -90, -70, -50)
            disease_risk.set(-120, -100, -90, -70, -50)
        }
    }
}

[building(type=house_stately_manor)]
struct HouseStatelyManor : HouseManor {
    function config(var p : building_static_params) {
        self.manor_config(p)
        self.villa_art(p, 34, 1)
        with (p) {
            desirability.value.set(4)
            desirability.step.set(2)
            desirability.radius.set(6)
            city_sound = "house_posh"
        }
        with (p.house_params()) {
            devolve_to = BuildingType.house_elegant_manor
        }
        with (p.house_params().model) {
            devolve_desirability.set(64, 66, 68, 68, 70)
            evolve_desirability.set(75, 77, 80, 80, 82)
            entertainment.set(55, 60, 70, 75, 80)
            religion.every(3)
            education.every(2)
            health.every(2)
            food_consumption_percentage.every(64)
            crime_risk.set(0, 3, 5, 13, 19)
            crime_risk_base.set(1, 1, 5, 5, 10)
            prosperity.set(950, 900, 800, 800, 750)
            max_people.every(124)
            tax_multiplier.set(16, 15, 13, 12, 12)
            malaria_risk.set(-120, -110, -100, -80, -60)
            disease_risk.set(-120, -110, -100, -80, -60)
        }
    }
}
