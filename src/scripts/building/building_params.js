log_info("akhenaten: building_params.js loaded")

/* for_type, __property_getter, __cost, __meta_text_id, __unique_building, flag, need, info_advisor, first_img, toString: native (js_register_building_params). */

BuildingParams.property.cost = { get: function() { return this.__cost() } }
BuildingParams.property.min_houses_coverage = { }
BuildingParams.property.building_size = { }
BuildingParams.property.labor_category = { }
BuildingParams.property.fire_proof = { }
BuildingParams.property.damage_proof = { }
BuildingParams.property.laborers = { }
BuildingParams.property.max_walkers = { }
BuildingParams.property.fire_risk = { }
BuildingParams.property.damage_risk = { }
BuildingParams.property.build_menu_text = { }
BuildingParams.property.info_sound = { }
BuildingParams.property.info_title_id = { }
BuildingParams.property.progress_max = { }
BuildingParams.property.production_rate = { }
BuildingParams.property.production_rate_dcy = { }
BuildingParams.property.second_input_load = { }
BuildingParams.property.production_divider = { }
BuildingParams.property.output_resource_second_rate = { }
BuildingParams.property.overlay = { }
BuildingParams.property.city_sound = { }
BuildingParams.property.max_service = { }
BuildingParams.property.max_storage_amount = { }
BuildingParams.property.meta_id = { }
BuildingParams.property.hide_in_debug = { }
BuildingParams.property.meta_text_id = { get: function() { return this.__meta_text_id() } }
BuildingParams.property.unique_building = { get: function() { return this.__unique_building() } }

BuildingParams.property.preview_image = { get: function() { return this.first_img("preview") } }