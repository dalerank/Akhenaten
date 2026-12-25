module house_cottage

require house

struct HouseCottage : House {
    function cottage_config(var p : building_static_params) {
        self.house_config(p)
        with (p) {
            desirability.step.set(1)
            desirability.step_size.set(1)
            city_sound = "house_poor"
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
            courthouse.every(0)
            food_types.every(1)
            linen.every(0)
            jewelry.every(0)
            beer.every(0)
            food_storage_multiplier.every(5)
        }
    }
}

[building(type=house_rough_cottage)]
struct HouseRoughCottage : HouseCottage {
    function config(var p : building_static_params) {
        self.cottage_config(p)
        self.plot_art(p, 28, 0)
        with (p) {
            desirability.value.set(-2)
            desirability.radius.set(2)
            crime.value.set(1)
            crime.step.set(1)
            crime.step_size.set(-1)
            crime.radius.set(4)
            fire_risk.set(5)
            damage_risk.set(3)
        }
        with (p.house_params()) {
            evolve_to = BuildingType.house_ordinary_cottage
            devolve_to = BuildingType.house_common_shanty
            variants_merged_inside._1 = Anim(pack = Pack.custom_house, offset = 3)
        }
        with (p.house_params().model) {
            devolve_desirability.set(0, 1, 2, 2, 2)
            evolve_desirability.set(6, 7, 8, 8, 9)
            entertainment.every(0)
            health.every(0)
            food_consumption_percentage.every(38)
            pottery.every(0)
            crime_risk.set(0, 16, 19, 26, 32)
            crime_risk_base.set(1, 17, 20, 30, 30)
            prosperity.set(35, 30, 25, 25, 25)
            max_people.every(13)
            tax_multiplier.set(3, 2, 2, 2, 1)
            malaria_risk.set(-120, 10, 0, 20, 30)
            disease_risk.set(-120, 5, 5, 20, 40)
        }
    }
}

[building(type=house_ordinary_cottage)]
struct HouseOrdinaryCottage : HouseCottage {
    function config(var p : building_static_params) {
        self.cottage_config(p)
        self.plot_art(p, 28, 2)
        with (p) {
            desirability.value.set(-2)
            desirability.radius.set(2)
            crime.value.set(0)
            crime.step.set(1)
            crime.step_size.set(-1)
            crime.radius.set(4)
            fire_risk.set(4)
            damage_risk.set(0)
        }
        with (p.house_params()) {
            evolve_to = BuildingType.house_modest_homestead
            devolve_to = BuildingType.house_rough_cottage
        }
        with (p.house_params().model) {
            devolve_desirability.set(4, 6, 6, 6, 7)
            evolve_desirability.set(10, 11, 12, 12, 13)
            entertainment.every(10)
            health.every(0)
            food_consumption_percentage.every(40)
            pottery.every(0)
            crime_risk.set(0, 15, 19, 26, 32)
            crime_risk_base.set(1, 17, 20, 30, 30)
            prosperity.set(40, 35, 30, 30, 30)
            max_people.every(15)
            tax_multiplier.set(3, 2, 2, 2, 2)
            malaria_risk.set(-120, 5, 0, 20, 30)
            disease_risk.set(-120, 3, 0, 10, 30)
        }
    }
}

[building(type=house_modest_homestead)]
struct HouseModestHomestead : HouseCottage {
    function config(var p : building_static_params) {
        self.cottage_config(p)
        self.plot_art(p, 29, 0)
        with (p) {
            desirability.value.set(-1)
            desirability.radius.set(1)
            fire_risk.set(4)
            damage_risk.set(4)
        }
        with (p.house_params()) {
            evolve_to = BuildingType.house_spacious_homestead
            devolve_to = BuildingType.house_ordinary_cottage
            variants._0 = Anim(pack = Pack.general, id = 29)
            variants._1 = Anim(pack = Pack.general, id = 29, offset = 1)
            variants._2 = Anim(pack = Pack.custom_house, offset = 0)
            variants._3 = Anim(pack = Pack.custom_house, offset = 1)
            variants._4 = Anim(pack = Pack.custom_house, offset = 2)
        }
        with (p.house_params().model) {
            devolve_desirability.set(8, 9, 10, 10, 11)
            evolve_desirability.set(14, 15, 16, 16, 17)
            entertainment.set(12, 13, 13, 15, 20)
            health.every(0)
            food_consumption_percentage.every(42)
            pottery.every(1)
            crime_risk.set(0, 14, 17, 23, 29)
            crime_risk_base.set(1, 15, 17, 25, 25)
            prosperity.set(45, 40, 35, 35, 35)
            max_people.every(16)
            tax_multiplier.set(4, 3, 2, 2, 2)
            malaria_risk.set(-120, 0, 0, 20, 20)
            disease_risk.set(-120, 0, 0, 10, 20)
        }
    }
}

[building(type=house_spacious_homestead)]
struct HouseSpaciousHomestead : HouseCottage {
    function config(var p : building_static_params) {
        self.cottage_config(p)
        self.plot_art(p, 29, 2)
        with (p) {
            desirability.value.set(-1)
            desirability.radius.set(1)
            fire_risk.set(4)
            damage_risk.set(4)
        }
        with (p.house_params()) {
            evolve_to = BuildingType.house_modest_apartment
            devolve_to = BuildingType.house_modest_homestead
        }
        with (p.house_params().model) {
            devolve_desirability.set(12, 13, 14, 14, 15)
            evolve_desirability.set(18, 19, 20, 20, 21)
            entertainment.set(14, 15, 16, 20, 25)
            health.every(1)
            food_consumption_percentage.every(44)
            pottery.every(1)
            crime_risk.set(0, 13, 17, 23, 29)
            crime_risk_base.set(1, 15, 17, 25, 25)
            prosperity.set(55, 50, 45, 45, 45)
            max_people.every(17)
            tax_multiplier.set(4, 3, 2, 2, 2)
            malaria_risk.set(-120, -10, 0, 0, 20)
            disease_risk.set(-120, -10, 0, 0, 10)
        }
    }
}
