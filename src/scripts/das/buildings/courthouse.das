module courthouse

require service
require building_config
require ../figures/walker_actions.das

[building(type=courthouse)]
struct Courthouse : AnimatedServiceBuilding {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 62)
            animations.base = Anim(pack = Pack.general, id = 62)
            animations.work = Anim(pos = int2(80, -80), pack = Pack.general, id = 62, offset = 1, max_frames = 11)
            labor_category = LaborCategory.infrastructure
            overlay = Overlay.couthouse
            min_houses_coverage = 100
            meta.text_id = 176
            meta.help_link = "message_building_courthouse"
            info_sound = "Wavs/forum.WAV"
            building_size = 3
            cost.set(30, 50, 100, 200, 400)
            desirability.value.set(8)
            desirability.step.set(2)
            desirability.step_size.set(-2)
            desirability.radius.set(3)
            crime.value.set(-5)
            crime.step.set(1)
            crime.step_size.set(-1)
            crime.radius.set(4)
            laborers.set(10)
            fire_risk.set(0)
            damage_risk.set(1)
            flags.is_administration = true
            flags.draw_normal_anim = true
        }
    }

    function spawn_figure() {
        self.spawn_fast_service_walker(FigureType.magistrate, int(LawWalkerAction.created))
    }
}
