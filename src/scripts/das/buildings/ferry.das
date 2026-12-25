module ferry

require waterside

[building(type=ferry)]
struct Ferry : Waterside {
    function config(var p : building_static_params) {
        self.waterside_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.terrain, id = 23)
            animations.base = Anim(pack = Pack.terrain, id = 23)
            animations.work = Anim(pack = Pack.terrain, id = 23)
            animations.minimap = Anim(pack = Pack.general, id = 149, offset = 210)
            labor_category = LaborCategory.government
            planner_update_rule.ferries = true
            fire_proof = true
            meta.text_id = 159
            meta.help_link = "message_game_concept_water_crossings"
            building_size = 2
            cost.set(8, 15, 30, 50, 100)
            desirability.value.set(-5)
            desirability.step.set(2)
            desirability.step_size.set(2)
            desirability.radius.set(4)
            laborers.set(5)
            fire_risk.set(0)
            damage_risk.set(2)
            flags.is_water_crossing = true
            flags.is_infrastructure = true
        }
        with (p.ferry()) {
            dock_wait_ticks_min = uint16(80)
            dock_wait_ticks_max = uint16(220)
            route_max_length = uint16(40)
            route_fan_half_width = uint16(5)
        }
    }
}
