module clay_pit

require industry
require building_config

[building(type=clay_pit)]
struct ClayPit : Industry {
    function override config(var p : building_static_params) {
        with (p) {
            animations.add("preview", Anim(pack = Pack.general, id = 40))
            animations.add("base", Anim(pack = Pack.general, id = 40))
            animations.add("work", Anim(pos = int2(18, -20), pack = Pack.general, id = 40, offset = 1, max_frames = 23, duration = 2))
            animations.add("flooded", Anim(pack = Pack.general, id = 40))
            overlay_anims.add("clay", OverlayAnim(pos = int2(65, 3), pack = Pack.general, id = 208, resource = Resource.clay, default_active = true))
            output.resource = Resource.clay
            progress_max = 200
            building_size = 2
            production_rate = 100
            meta.text_id = 121
            meta.help_link = "message_building_clay_pit"
            info_sound = "Wavs/clay.wav"
            city_sound = "clay_pit"
            needs.nearby_water = true
            flags.is_extractor = true
            flags.is_industry = true
            flags.work_anim = true
            labor_category = LaborCategory.industry_commerce
            cost.set(8, 15, 30, 50, 100)
            desirability.value.set(-3)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(2)
            laborers.set(8)
            fire_risk.set(0)
            damage_risk.set(1)
        }
    }

    function override fire_risk(value : int) : int {
        return game_feature("gameplay_change_fire_risk_clay_pit_reduced") ? value / 2 : value
    }

    function override on_before_flooded() {
        b.destroy_reason = DestroyReason.flooded
        b.set_flag(BuildingFlag.non_deletable, true)
        b.num_workers = 0
        b.progress = 0
        if (game_feature("gameplay_change_random_mine_or_pit_collapses_take_money")) {
            finance_request(FinanceRequestType.disasters, 250)
        }
    }

    function override spawn_figure() {
        if (b.destroy_reason == DestroyReason.flooded) {
            return
        }
        b.base_spawn_figure()
    }

    function override update_production() {
        if (b.destroy_reason == DestroyReason.flooded) {
            return
        }
        var best_tile = int2(-1, -1)
        var best_clay = 0
        for (dy in range(b.size)) {
            for (dx in range(b.size)) {
                let tile = b.tile + int2(dx, dy)
                let clay = map_clay(tile)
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
            map_clay_deplete(best_tile, delta)
        }
    }

    function override produce_uptick_per_day() {
        b.base_produce_uptick_per_day()
        b.produce_uptick += self.ptah_complex_bonus()
    }

    function override update_graphic() {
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
