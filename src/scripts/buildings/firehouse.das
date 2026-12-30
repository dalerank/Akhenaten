module firehouse

require service
require building_config
require ../figures/walker_actions.das

[building(type=firehouse)]
struct Firehouse : AnimatedServiceBuilding {
    function config(var p : building_static_params) {
        p {
            building_size = 1
            cost = (6, 12, 25, 40, 60)
            laborers = 6
            fire_risk = 0
            damage_risk = 0
            labor_category = LaborCategory.infrastructure
            overlay = Overlay.fire
            min_houses_coverage = 101
            info_sound = "Wavs/prefecture.wav"

            meta { text_id = 164; help_link = "message_building_firehouse" }
            flags { is_infrastructure = true; keeps_visitor_paths = true; draw_normal_anim = true }
            desirability { value = -2; step = 1; step_size = 1; radius = 2 }

            animations {
                Anim preview { pack = Pack.general; id = 78 }
                Anim base { pack = Pack.general; id = 78 }
                Anim work { pos = (25, -30); pack = Pack.general; id = 78; offset = 1; max_frames = 11 }
            }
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
