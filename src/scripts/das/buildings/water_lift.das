module water_lift

require waterside

[building(type=water_lift)]
struct WaterLift : Waterside {
    function config(var p : building_static_params) {
        self.waterside_config(p)
        p {
            building_size = 2
            cost = (6, 12, 25, 50, 100)
            laborers = 8
            fire_risk = 0
            damage_risk = 3
            labor_category = LaborCategory.food_production
            fire_proof = true
            info_sound = "Wavs/waterwheel.WAV"
            city_sound = "water_lift"

            meta { text_id = 107; help_link = "message_game_concept_irrigation" }
            flags { draw_normal_anim = true }
            desirability { value = -3; step = 1; step_size = 1; radius = 3 }
            needs { floodplain_shoreline = true }
            planner_update_rule { canals = true }

            animations {
                Anim preview { path = "pharaoh_terrain/transport_00029" }
                Anim base { path = "pharaoh_terrain/transport_00029" }
                Anim base_no_water { path = "pharaoh_terrain/transport_00033" }
                Anim base_floodplain { path = "pharaoh_terrain/transport_00037" }
                Anim work_n {
                    pos = (50, 15)
                    path = "sprambient/shadne_00038"
                    max_frames = 12
                    duration = 8
                    internal_offset = true
                }
                Anim work_e {
                    pos = (54, 14)
                    path = "sprambient/shadse_00051"
                    max_frames = 12
                    duration = 8
                    internal_offset = true
                }
                Anim work_s {
                    pos = (60, 15)
                    path = "sprambient/shadsw_00064"
                    max_frames = 12
                    duration = 8
                    internal_offset = true
                }
                Anim work_w {
                    pos = (68, 20)
                    path = "sprambient/shadnw_00077"
                    max_frames = 12
                    duration = 8
                    internal_offset = true
                }
                Anim minimap { pack = Pack.general; id = 151 }
            }

            water_lift {
                irrigation_radius = 2
                base_irrigation_value = 32
            }
        }
    }

    function highlight_waypoints() {
        b.base_highlight_waypoints()
        self.highlight_access_tiles()
        b.water_output_tile(0).highlight(HighlightMode.yellow)
        b.water_output_tile(1).highlight(HighlightMode.yellow)
    }
}
