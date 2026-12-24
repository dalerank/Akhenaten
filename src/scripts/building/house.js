log_info("akhenaten: building_house.js loaded")

/* Constructor, prototype chain, __property_getter, get/set food+inv, toString: native (js_register_house). */

House.property.population = { }
House.property.tax_coverage = { }
House.property.tax_bonus = { }
House.property.tax_income_or_storage = { }
House.property.tax_income = { }
House.property.house_happiness = { }
House.property.current_desirability = { }
House.property.has_water_access = { }
House.property.has_well_access = { }
House.property.water_supply = { }
House.property.entertainment = { }
House.property.bazaar_access = { }
House.property.education = { }
House.property.school = { }
House.property.library = { }
House.property.academy = { }
House.property.magistrate = { }
House.property.num_gods = { }
House.property.shrine_access = { }
House.property.temple_osiris = { }
House.property.temple_ra = { }
House.property.temple_ptah = { }
House.property.temple_seth = { }
House.property.temple_bast = { }
House.property.dentist = { }
House.property.apothecary = { }
House.property.health = { }
House.property.mortuary = { }
House.property.physician = { }
House.property.booth_juggler = { }
House.property.senet_player = { }
House.property.zookeeper = { }
House.property.frog_infest_days = { }
House.property.bandstand_juggler = { }
House.property.bandstand_musician = { }
House.property.pavillion_musician = { }
House.property.pavillion_dancer = { }
House.property.criminal_active = { }
House.property.worst_desirability_building_id = { }
House.property.fancy_bazaar_access = { }
House.property.no_space_to_expand = { }
House.property.evolve_text = { }

House.property.population_room = { get: function() { return this.__population_room() } }
House.property.tax_income_deben = { get: function() { return this.__tax_income_deben() } }
House.property.level = { get: function() { return this.__house_level() } }
House.property.model = { get: function() { return city.get_house_model(this.level) } }
House.property.is_vacant_lot = { get: function() { return this.__is_vacant_lot() } }
House.property.num_foods = { }
