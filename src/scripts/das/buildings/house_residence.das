module house_residence

require house

struct HouseResidence : House {
    function residence_config(var p : building_static_params) {
        self.house_config(p)
        with (p) {
        }
        with (p.house_params()) {
            can_merge = true
            merge_before_evolve = false
        }
        with (p.house_params().model) {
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

[building(type=house_common_residence)]
struct HouseCommonResidence : HouseResidence {
    function config(var p : building_static_params) {
        self.residence_config(p)
        self.plot_art(p, 31, 0)
        with (p) {
            desirability.value.set(0)
            desirability.step.set(0)
            desirability.step_size.set(0)
            desirability.radius.set(0)
            fire_risk.set(4)
            damage_risk.set(4)
            city_sound = "house_medium"
        }
        with (p.house_params()) {
            evolve_to = BuildingType.house_spacious_residence
        }
        with (p.house_params().model) {
            devolve_desirability.set(26, 27, 29, 29, 30)
            evolve_desirability.set(37, 38, 40, 40, 41)
            entertainment.set(20, 25, 30, 35, 40)
            religion.every(1)
            dentist.every(0)
            food_types.every(1)
            food_consumption_percentage.every(50)
            linen.every(0)
            crime_risk.set(0, 10, 13, 19, 25)
            crime_risk_base.set(1, 8, 12, 15, 20)
            prosperity.set(80, 70, 60, 60, 60)
            max_people.every(80)
            tax_multiplier.set(5, 4, 3, 3, 3)
            malaria_risk.set(-120, -40, -30, -10, 0)
            disease_risk.set(-120, -40, -30, -10, 0)
        }
    }
}

[building(type=house_spacious_residence)]
struct HouseSpaciousResidence : HouseResidence {
    function config(var p : building_static_params) {
        self.residence_config(p)
        self.plot_art(p, 31, 2)
        with (p) {
            desirability.value.set(0)
            desirability.step.set(0)
            desirability.step_size.set(0)
            desirability.radius.set(0)
            fire_risk.set(4)
            damage_risk.set(4)
            city_sound = "house_medium"
        }
        with (p.house_params()) {
            evolve_to = BuildingType.house_elegant_residence
            devolve_to = BuildingType.house_common_residence
        }
        with (p.house_params().model) {
            devolve_desirability.set(33, 34, 36, 36, 37)
            evolve_desirability.set(45, 46, 48, 48, 50)
            entertainment.set(25, 30, 35, 40, 45)
            religion.every(1)
            dentist.every(1)
            food_types.every(2)
            food_consumption_percentage.every(52)
            linen.every(0)
            crime_risk.set(0, 9, 13, 19, 25)
            crime_risk_base.set(1, 8, 12, 15, 20)
            prosperity.set(90, 80, 70, 70, 65)
            max_people.every(84)
            tax_multiplier.set(5, 4, 3, 3, 3)
            malaria_risk.set(-120, -50, -40, -20, 0)
            disease_risk.set(-120, -50, -40, -20, 0)
        }
    }
}

[building(type=house_elegant_residence)]
struct HouseElegantResidence : HouseResidence {
    function config(var p : building_static_params) {
        self.residence_config(p)
        self.plot_art(p, 32, 0)
        with (p) {
            desirability.value.set(1)
            desirability.step.set(2)
            desirability.step_size.set(-1)
            desirability.radius.set(2)
            fire_risk.set(3)
            damage_risk.set(5)
            city_sound = "house_good"
        }
        with (p.house_params()) {
            evolve_to = BuildingType.house_fancy_residence
            devolve_to = BuildingType.house_spacious_residence
        }
        with (p.house_params().model) {
            devolve_desirability.set(40, 41, 43, 43, 45)
            evolve_desirability.set(50, 51, 53, 53, 55)
            entertainment.set(30, 35, 40, 45, 50)
            religion.every(1)
            dentist.every(1)
            food_types.every(2)
            food_consumption_percentage.every(54)
            linen.every(1)
            crime_risk.set(0, 8, 11, 17, 23)
            crime_risk_base.set(1, 5, 8, 10, 15)
            prosperity.set(100, 90, 80, 75, 70)
            max_people.every(88)
            tax_multiplier.set(6, 5, 4, 4, 3)
            malaria_risk.set(-120, -60, -50, -30, -10)
            disease_risk.set(-120, -60, -50, -30, -10)
        }
    }
}

[building(type=house_fancy_residence)]
struct HouseFancyResidence : HouseResidence {
    function config(var p : building_static_params) {
        self.residence_config(p)
        self.plot_art(p, 32, 2)
        with (p) {
            desirability.value.set(2)
            desirability.step.set(1)
            desirability.step_size.set(-1)
            desirability.radius.set(2)
            fire_risk.set(3)
            damage_risk.set(5)
            city_sound = "house_good"
        }
        with (p.house_params()) {
            devolve_to = BuildingType.house_elegant_residence
        }
        with (p.house_params().model) {
            devolve_desirability.set(45, 46, 48, 48, 50)
            evolve_desirability.set(55, 56, 58, 58, 60)
            entertainment.set(35, 40, 45, 50, 55)
            religion.every(2)
            dentist.every(1)
            food_types.every(2)
            food_consumption_percentage.every(56)
            linen.every(1)
            crime_risk.set(0, 7, 11, 17, 23)
            crime_risk_base.set(1, 5, 8, 10, 15)
            prosperity.set(120, 100, 90, 80, 75)
            max_people.every(92)
            tax_multiplier.set(6, 5, 4, 4, 4)
            malaria_risk.set(-120, -70, -60, -40, -20)
            disease_risk.set(-120, -70, -60, -40, -20)
        }
    }
}
