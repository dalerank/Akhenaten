module architect_post

require service
require building_config
require ../figures/walker_actions.das

[building(type=architect_post)]
struct ArchitectPost : AnimatedServiceBuilding {
    function config(var p : building_static_params) {
        with (p) {
            animations.preview = Anim(pack = Pack.general, id = 81)
            animations.base = Anim(pack = Pack.general, id = 81)
            animations.work = Anim(pos = int2(20, -35), pack = Pack.general, id = 81, offset = 1, max_frames = 11)
            labor_category = LaborCategory.infrastructure
            overlay = Overlay.damage
            city_sound = "engineers_post"
            min_houses_coverage = 101
            meta.text_id = 104
            meta.help_link = "message_building_architect_post"
            info_sound = "Wavs/eng.wav"
            building_size = 1
            cost.set(6, 12, 25, 40, 60)
            laborers.set(5)
            fire_risk.set(0)
            damage_risk.set(0)
            flags.is_infrastructure = true
            flags.keeps_visitor_paths = true
            flags.draw_normal_anim = true
        }
    }

    function spawn_figure() {
        self.spawn_roamer(FigureType.architect, int(ArchitectAction.created))
    }
}
