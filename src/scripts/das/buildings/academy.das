module academy

require service
require building_config

[building(type=academy)]
struct Academy : ServiceBuilding {
    function config(var p : building_static_params) {
        with (p) {
            hide_in_debug = true
            animations.preview = Anim(pack = Pack.general, id = 44)
            animations.base = Anim(pack = Pack.general, id = 44)
            animations.work = Anim(pos = int2(36, -4), pack = Pack.general, id = 44, offset = 1, max_frames = 18)
            labor_category = LaborCategory.education
            overlay = Overlay.education
            min_houses_coverage = 50
            max_service = 100
            building_size = 2
            cost.set(200, 250, 300, 400, 500)
            desirability.value.set(-3)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(3)
            laborers.set(20)
            fire_risk.set(4)
            damage_risk.set(1)
            flags.draw_normal_anim = true
            flags.work_anim = true
        }
    }

    function spawn_figure() {
        self.spawn_roamer(FigureType.academy_scriber, int(RoamerAction.roaming))
    }
}
