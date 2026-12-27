module ferry

require waterside

[building(type=ferry)]
struct Ferry : Waterside {
    function config(var p : building_static_params) {
        self.waterside_config(p)
        p {
            building_size = 2
            cost = (8, 15, 30, 50, 100)
            laborers = 5
            fire_risk = 0
            damage_risk = 2
            labor_category = LaborCategory.government
            fire_proof = true

            meta { text_id = 159; help_link = "message_game_concept_water_crossings" }
            flags { is_water_crossing = true; is_infrastructure = true }
            desirability { value = -5; step = 2; step_size = 2; radius = 4 }
            planner_update_rule { ferries = true }

            animations {
                Anim preview { pack = Pack.terrain; id = 23 }
                Anim base { pack = Pack.terrain; id = 23 }
                Anim work { pack = Pack.terrain; id = 23 }
                Anim minimap { pack = Pack.general; id = 149; offset = 210 }
            }

            ferry {
                dock_wait_ticks_min = 80
                dock_wait_ticks_max = 220
                route_max_length = 40
                route_fan_half_width = 5
            }
        }
    }
}
