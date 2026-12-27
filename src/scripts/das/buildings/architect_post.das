module architect_post

require service
require building_config
require ../figures/walker_actions.das

[building(type=architect_post)]
struct ArchitectPost : AnimatedServiceBuilding {
    function config(var p : building_static_params) {
        p {
            building_size = 1
            cost = (6, 12, 25, 40, 60)
            laborers = 5
            fire_risk = 0
            damage_risk = 0
            labor_category = LaborCategory.infrastructure
            overlay = Overlay.damage
            city_sound = "engineers_post"
            min_houses_coverage = 101
            info_sound = "Wavs/eng.wav"

            meta { text_id = 104; help_link = "message_building_architect_post" }
            flags { is_infrastructure = true; keeps_visitor_paths = true; draw_normal_anim = true }

            animations {
                Anim preview { pack = Pack.general; id = 81 }
                Anim base { pack = Pack.general; id = 81 }
                Anim work { pos = (20, -35); pack = Pack.general; id = 81; offset = 1; max_frames = 11 }
            }
        }
    }

    function spawn_figure() {
        self.spawn_roamer(FigureType.architect, int(ArchitectAction.created))
    }
}
