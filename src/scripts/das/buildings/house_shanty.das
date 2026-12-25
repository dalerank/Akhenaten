module house_shanty

require house

struct HouseShanty : House {
    function shanty_config(var p : building_static_params) {
        self.house_config(p)
        with (p) {
            desirability.value.set(-2)
            desirability.step.set(1)
            desirability.step_size.set(1)
            crime.step.set(1)
            crime.step_size.set(-1)
            crime.radius.set(4)
            city_sound = "house_slum"
        }
        with (p.house_params()) {
            can_merge = true
            merge_before_evolve = true
        }
        with (p.house_params().model) {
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

[building(type=house_crude_hut)]
struct HouseCrudeHut : HouseShanty {
    function config(var p : building_static_params) {
        self.shanty_config(p)
        self.plot_art(p, 26, 0)
        with (p) {
            meta.text_id = 65535
            meta.help_link = "message_housing_and_desirability"
            animations.preview = Anim(pack = Pack.general, id = 36)
            animations.base = Anim(pack = Pack.general, id = 36)
            planner_update_rule.is_draggable = true
            cost.set(5, 10, 20, 40, 50)
            laborers.set(0)
            desirability.radius.set(3)
            crime.value.set(5)
            fire_risk.set(3)
            damage_risk.set(0)
        }
        with (p.house_params()) {
            evolve_to = BuildingType.house_sturdy_hut
            skip_devolve_delay = true
        }
        with (p.house_params().model) {
            devolve_desirability.every(-99)
            evolve_desirability.every(-10)
            water.every(0)
            religion.every(0)
            food.every(0)
            food_types.every(0)
            food_consumption_percentage.every(30)
            crime_risk.set(0, 20, 30, 40, 50)
            crime_risk_base.set(1, 22, 25, 35, 35)
            prosperity.set(15, 10, 5, 5, 5)
            max_people.every(5)
            tax_multiplier.set(2, 1, 1, 1, 1)
            malaria_risk.set(-120, 40, 50, 60, 70)
            disease_risk.set(-120, 30, 40, 60, 70)
        }
    }
}

[building(type=house_sturdy_hut)]
struct HouseSturdyHut : HouseShanty {
    function config(var p : building_static_params) {
        self.shanty_config(p)
        self.plot_art(p, 26, 2)
        with (p) {
            desirability.radius.set(3)
            crime.value.set(4)
            fire_risk.set(3)
            damage_risk.set(0)
        }
        with (p.house_params()) {
            evolve_to = BuildingType.house_meager_shanty
            devolve_to = BuildingType.house_crude_hut
        }
        with (p.house_params().model) {
            devolve_desirability.every(-12)
            evolve_desirability.set(-7, -6, -5, -5, -5)
            water.every(1)
            religion.every(0)
            food.every(0)
            food_types.every(0)
            food_consumption_percentage.every(32)
            crime_risk.set(0, 19, 27, 36, 45)
            crime_risk_base.set(1, 22, 25, 35, 35)
            prosperity.set(20, 15, 10, 10, 10)
            max_people.every(7)
            tax_multiplier.set(2, 1, 1, 1, 1)
            malaria_risk.set(-120, 30, 40, 50, 70)
            disease_risk.set(-120, 20, 30, 50, 60)
        }
    }
}

[building(type=house_meager_shanty)]
struct HouseMeagerShanty : HouseShanty {
    function config(var p : building_static_params) {
        self.shanty_config(p)
        self.plot_art(p, 27, 0)
        with (p) {
            desirability.radius.set(2)
            crime.value.set(3)
            fire_risk.set(20)
            damage_risk.set(0)
        }
        with (p.house_params()) {
            evolve_to = BuildingType.house_common_shanty
            devolve_to = BuildingType.house_sturdy_hut
        }
        with (p.house_params().model) {
            devolve_desirability.set(-9, -8, -7, -7, -7)
            evolve_desirability.set(-2, -1, 0, 0, 0)
            water.every(1)
            religion.every(0)
            food.every(1)
            food_types.every(1)
            food_consumption_percentage.every(34)
            crime_risk.set(0, 18, 24, 32, 40)
            crime_risk_base.set(1, 20, 22, 30, 30)
            prosperity.set(25, 20, 15, 15, 15)
            max_people.every(9)
            tax_multiplier.set(3, 2, 1, 1, 1)
            malaria_risk.set(-120, 20, 40, 50, 60)
            disease_risk.set(-120, 10, 20, 40, 60)
        }
    }
}

[building(type=house_common_shanty)]
struct HouseCommonShanty : HouseShanty {
    function config(var p : building_static_params) {
        self.shanty_config(p)
        self.plot_art(p, 27, 2)
        with (p) {
            desirability.radius.set(2)
            crime.value.set(2)
            fire_risk.set(4)
            damage_risk.set(4)
        }
        with (p.house_params()) {
            evolve_to = BuildingType.house_rough_cottage
            devolve_to = BuildingType.house_meager_shanty
        }
        with (p.house_params().model) {
            devolve_desirability.set(-4, -3, -2, -2, -2)
            evolve_desirability.set(2, 3, 4, 4, 4)
            water.every(1)
            religion.every(1)
            food.every(1)
            food_types.every(1)
            food_consumption_percentage.every(36)
            crime_risk.set(0, 17, 21, 28, 35)
            crime_risk_base.set(1, 20, 22, 30, 30)
            prosperity.set(30, 25, 20, 20, 20)
            max_people.every(11)
            tax_multiplier.set(3, 2, 1, 1, 1)
            malaria_risk.set(-120, 20, 30, 50, 60)
            disease_risk.set(-120, 8, 10, 30, 50)
        }
    }
}
