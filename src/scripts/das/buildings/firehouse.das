module firehouse

require service
require building_config
require ../figures/walker_actions.das

[building(type=firehouse)]
struct Firehouse : AnimatedServiceBuilding {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 78)
            animations.base = Anim(pack = Pack.general, id = 78)
            animations.work = Anim(pos = int2(25, -30), pack = Pack.general, id = 78, offset = 1, max_frames = 11)
            labor_category = LaborCategory.infrastructure
            overlay = Overlay.fire
            min_houses_coverage = 101
            meta.text_id = 164
            meta.help_link = "message_building_firehouse"
            info_sound = "Wavs/prefecture.wav"
            building_size = 1
            cost.set(6, 12, 25, 40, 60)
            desirability.value.set(-2)
            desirability.step.set(1)
            desirability.step_size.set(1)
            desirability.radius.set(2)
            laborers.set(6)
            fire_risk.set(0)
            damage_risk.set(0)
            flags.is_infrastructure = true
            flags.keeps_visitor_paths = true
            flags.draw_normal_anim = true
        }
    }

    function spawn_figure() {
        self.spawn_roamer(FigureType.fireman, int(FiremanAction.created))
    }

    function update_month() {
        b.base_update_month()
        let served = int(b.buildings_served_this_month)
        if (served > 0) {
            b.months_active = uint16(int(b.months_active) + 1)
        }
        b.total_buildings_served = uint16(int(b.total_buildings_served) + served)
        b.buildings_served_this_year = uint16(int(b.buildings_served_this_year) + served)
        b.buildings_served_this_month = uint16(0)
    }

    function update_year() {
        b.base_update_year()
        b.buildings_served_this_year = uint16(0)
    }
}
