module library

require education
require building_config

struct Config {
    spawn_delays : int[5] = fixed_array(5, 10, 25, 50, 100)
    walker_cost : int[5] = fixed_array(5, 10, 20, 40, 60)
    ptah_oracle_walker_cost_pct : int[5] = fixed_array(12, 60, 60, 70, 90)
}

let settings = Config()

[building(type=library)]
struct Library : PapyrusSchool {
    function config(var p : building_static_params) {
        p {
            building_size = 3
            cost = (90, 360, 450, 540, 675)
            laborers = 30
            fire_risk = (6, 25, 30, 36, 45)
            damage_risk = (1, 3, 5, 6, 7)
            labor_category = LaborCategory.education
            overlay = Overlay.library
            min_houses_coverage = 50
            max_service = 800
            max_storage_amount = 500

            meta { text_id = 87; help_link = "message_building_library" }
            flags { draw_normal_anim = true }
            desirability { value = 8; step = 2; step_size = -2; radius = 6 }
            input { resource = Resource.papyrus }

            animations {
                Anim preview { pack = Pack.general; id = 43 }
                Anim base { pack = Pack.general; id = 43 }
                Anim work { pos = (48, -20); pack = Pack.general; id = 43; offset = 1; max_frames = 12; duration = 8 }
            }
        }
    }

    function spawn_figure() {
        let cost = self.walker_cost(settings.walker_cost, settings.ptah_oracle_walker_cost_pct)
        self.spawn_stock_walker(FigureType.librarian, Resource.papyrus, cost, settings.spawn_delays)
    }

    function update_graphic() {
        b.base_update_graphic()
        b.set_animation(b.play_animation ? "work" : "base")
    }
}
