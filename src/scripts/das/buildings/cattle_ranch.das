module cattle_ranch

require industry
require building_config

[building(type=cattle_ranch)]
struct CattleRanch : Industry {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 105)
            animations.base = Anim(pack = Pack.general, id = 105)
            animations.work = Anim(pack = Pack.general, id = 105, offset = 1, max_frames = 12)
            animations.minimap = Anim(pack = Pack.general, id = 149, offset = 160)
            overlay_anims.straw = OverlayAnim(pos = int2(70, 40), pack = Pack.general, id = 206, resource = Resource.straw, stack = true, step = int2(5, -5), max_count = 8, default_active = true)
            min_houses_coverage = 100
            input.resource = Resource.straw
            output.resource = Resource.meat
            building_size = 3
            meta.text_id = 117
            meta.help_link = "message_building_cattle_ranch"
            info_sound = "Wavs/cowfarm_r.wav"
            info_advisors.set(int(Advisor.labor))
            city_sound = "cowfarm"
            labor_category = LaborCategory.food_production
            cost.set(15, 20, 30, 50, 80)
            desirability.value.set(-4)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(4)
            laborers.set(12)
            fire_risk.set(1)
            damage_risk.set(2)
            flags.is_food = true
            flags.work_anim = true
        }
    }

    function update_animation() {
        b.base_update_animation()
        if (b.play_animation && (b.stored_resource(Resource.straw) < 100 || b.worker_percentage < 50)) {
            b.play_animation = false
        }
    }
}
