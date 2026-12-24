module water_lift

require waterside

[building(type=water_lift)]
struct WaterLift : Waterside {
    function config(var p : building_static_params) {
        self.waterside_config(p)
        with (p) {
            animations.preview = Anim(path = "pharaoh_terrain/transport_00029")
            animations.base = Anim(path = "pharaoh_terrain/transport_00029")
            animations.base_no_water = Anim(path = "pharaoh_terrain/transport_00033")
            animations.base_floodplain = Anim(path = "pharaoh_terrain/transport_00037")
            animations.work_n = Anim(pos = int2(50, 15), path = "sprambient/shadne_00038", max_frames = 12, duration = 8, internal_offset = true)
            animations.work_e = Anim(pos = int2(54, 14), path = "sprambient/shadse_00051", max_frames = 12, duration = 8, internal_offset = true)
            animations.work_s = Anim(pos = int2(60, 15), path = "sprambient/shadsw_00064", max_frames = 12, duration = 8, internal_offset = true)
            animations.work_w = Anim(pos = int2(68, 20), path = "sprambient/shadnw_00077", max_frames = 12, duration = 8, internal_offset = true)
            animations.minimap = Anim(pack = Pack.general, id = 151)
            labor_category = LaborCategory.food_production
            planner_update_rule.canals = true
            needs.floodplain_shoreline = true
            fire_proof = true
            meta.text_id = 107
            meta.help_link = "message_game_concept_irrigation"
            info_sound = "Wavs/waterwheel.WAV"
            city_sound = "water_lift"
            building_size = 2
            cost.set(6, 12, 25, 50, 100)
            desirability.value.set(-3)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(3)
            laborers.set(8)
            fire_risk.set(0)
            damage_risk.set(3)
            flags.draw_normal_anim = true
        }
        with (p.water_lift()) {
            irrigation_radius = uint8(2)
            base_irrigation_value = uint8(32)
        }
    }

    function highlight_waypoints() {
        b.base_highlight_waypoints()
        self.highlight_access_tiles()
        b.water_output_tile(0).highlight(HighlightMode.yellow)
        b.water_output_tile(1).highlight(HighlightMode.yellow)
    }
}
