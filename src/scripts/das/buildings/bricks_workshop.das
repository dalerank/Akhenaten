module bricks_workshop

require workshop
require building_config

[building(type=bricks_workshop)]
struct BricksWorkshop : Workshop {
    function config(var p : building_static_params) {
        self.workshop_config(p)
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 124)
            animations.base = Anim(pack = Pack.general, id = 124)
            animations.work = Anim(pos = int2(46, -20), pack = Pack.general, id = 124, offset = 1, max_frames = 10, duration = 5)
            overlay_anims.clay = OverlayAnim(pos = int2(46, 25), pack = Pack.general, id = 207, resource = Resource.clay, stack = true, step = int2(5, -5), max_count = 8, default_active = true)
            overlay_anims.straw = OverlayAnim(pos = int2(51, 18), pack = Pack.general, id = 206, resource = Resource.straw, stack = true, step = int2(5, -5), max_count = 8, default_active = true)
            input.resource = Resource.clay
            input.resource_second = Resource.straw
            output.resource = Resource.bricks
            second_input_load = 25
            progress_max = 400
            production_rate = 20
            production_rate_dcy.set(100, 80, 70, 60, 50)
            labor_category = LaborCategory.industry_commerce
            meta.text_id = 180
            meta.help_link = "message_building_brickworks"
            info_sound = "Wavs/brick.wav"
            info_advisors.set(int(Advisor.labor))
            cost.set(12, 20, 30, 40, 50)
            desirability.value.set(-4)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(4)
            laborers.set(12)
            fire_risk.set(2)
            damage_risk.set(3)
        }
    }

    function produce_uptick_per_day() {
        b.base_produce_uptick_per_day()
        b.produce_uptick += self.ptah_altar_bonus()
    }
}
