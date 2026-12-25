module scribal_school

require education
require building_config

struct Config {
    spawn_delays : int[5] = fixed_array(5, 10, 25, 50, 100)
    walker_cost : int[5] = fixed_array(2, 5, 10, 20, 40)
    ptah_oracle_walker_cost_pct : int[5] = fixed_array(12, 60, 60, 70, 90)
}

let settings = Config()

[building(type=scribal_school)]
struct ScribalSchool : PapyrusSchool {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 42)
            animations.base = Anim(pack = Pack.general, id = 42)
            animations.work = Anim(pos = int2(2, -25), pack = Pack.general, id = 42, offset = 1, max_frames = 11, duration = 4, can_reverse = true)
            overlay_anims.papyrus = OverlayAnim(pos = int2(61, 14), pack = Pack.general, id = 207, resource = Resource.papyrus, stack = true, step = int2(5, -5), max_count = 8, default_active = true)
            input.resource = Resource.papyrus
            labor_category = LaborCategory.education
            overlay = Overlay.scribal_school
            min_houses_coverage = 50
            max_service = 300
            meta.text_id = 85
            meta.help_link = "message_building_scribal_school"
            info_sound = "Wavs/school_scribe.wav"
            building_size = 2
            cost.set(30, 120, 150, 180, 225)
            desirability.value.set(4)
            desirability.step.set(1)
            desirability.step_size.set(-1)
            desirability.radius.set(4)
            laborers.set(10)
            fire_risk.set(6, 25, 30, 36, 45)
            damage_risk.set(0)
            flags.work_anim = true
        }
    }

    function spawn_figure() {
        let cost = self.walker_cost(settings.walker_cost, settings.ptah_oracle_walker_cost_pct)
        self.spawn_stock_walker(FigureType.teacher, Resource.papyrus, cost, settings.spawn_delays)
    }
}
