module clay_pit

require industry
require building_config

[building(type=clay_pit)]
struct ClayPit : Industry {
    function config(var p : building_static_params) {
        p {
            building_size = 2
            cost = (8, 15, 30, 50, 100)
            laborers = 8
            fire_risk = 0
            damage_risk = 1
            progress_max = 200
            production_rate = 100
            info_sound = "Wavs/clay.wav"
            city_sound = "clay_pit"
            labor_category = LaborCategory.industry_commerce

            meta { text_id = 121; help_link = "message_building_clay_pit" }
            flags { is_extractor = true; is_industry = true; work_anim = true }
            desirability { value = -3; step = 1; step_size = 1; radius = 2 }
            output { resource = Resource.clay }
            needs { nearby_water = true }

            animations {
                Anim preview { pack = Pack.general; id = 40 }
                Anim base { pack = Pack.general; id = 40 }
                Anim work { pos = (18, -20); pack = Pack.general; id = 40; offset = 1; max_frames = 23; duration = 2 }
                Anim flooded { pack = Pack.general; id = 40 }
            }

            overlay_anims {
                OverlayAnim clay {
                    pos = (65, 3)
                    pack = Pack.general
                    id = 208
                    resource = Resource.clay
                    default_active = true
                }
            }
        }
    }

    function fire_risk(value : int) : int {
        return game_feature("gameplay_change_fire_risk_clay_pit_reduced") ? value / 2 : value
    }

    function on_before_flooded() {
        b.destroy_reason = DestroyReason.flooded
        b.set_flag(BuildingFlag.non_deletable, true)
        b.num_workers = 0
        b.progress = 0
        if (game_feature("gameplay_change_random_mine_or_pit_collapses_take_money")) {
            finance_request(FinanceRequestType.requests_and_festivals, 250)
        }
    }

    function spawn_figure() {
        if (b.destroy_reason == DestroyReason.flooded) {
            return
        }
        b.base_spawn_figure()
    }

    function update_production() {
        if (b.destroy_reason == DestroyReason.flooded) {
            return
        }
        var best_tile = Tile()
        var best_clay = 0
        for (dy in range(b.size)) {
            for (dx in range(b.size)) {
                let tile = b.tile + int2(dx, dy)
                let clay = tile.clay()
                if (clay > best_clay) {
                    best_tile = tile
                    best_clay = clay
                }
            }
        }
        if (best_clay <= 0) {
            return
        }
        let progress = b.progress
        b.base_update_production()
        let delta = b.progress - progress
        if (delta > 0) {
            best_tile.deplete_clay(delta)
        }
    }

    function produce_uptick_per_day() {
        b.base_produce_uptick_per_day()
        b.produce_uptick += self.ptah_complex_bonus()
    }

    function update_graphic() {
        b.base_update_graphic()
        if (b.destroy_reason != DestroyReason.simple) {
            b.play_animation = false
            b.set_animation("flooded")
            b.remove_overlay("clay")
            return
        }
        b.add_overlay("clay")
        b.set_animation(b.play_animation ? "work" : "none")
    }
}
