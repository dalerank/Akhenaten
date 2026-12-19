module clay_pit

require industry
require building_config

[building(type=clay_pit)]
struct ClayPit : Industry {
    function config(var p : building_static_params) {
        with (p) {
            animations.add("preview", Anim(pack = PACK_GENERAL, id = 40))
            animations.add("base", Anim(pack = PACK_GENERAL, id = 40))
            animations.add("work", Anim(pos = int2(18, -20), pack = PACK_GENERAL, id = 40, offset = 1, max_frames = 23, duration = 2))
            animations.add("flooded", Anim(pack = PACK_GENERAL, id = 40))
            overlay_anims.add("clay", OverlayAnim(pos = int2(65, 3), pack = PACK_GENERAL, id = 208, resource = RESOURCE_CLAY, default_active = true))
            output.resource = RESOURCE_CLAY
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
            labor_category = LABOR_CATEGORY_INDUSTRY_COMMERCE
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

    function produce_uptick_per_day() {
        b.produce_uptick += self.ptah_complex_bonus()
    }

    function update_graphic() {
        if (b.destroy_reason != DESTROY_SIMPLE) {
            b.play_animation = false
            b.set_animation("flooded")
            b.remove_overlay("clay")
            return
        }
        b.add_overlay("clay")
        b.set_animation(b.play_animation ? "work" : "none")
    }
}
