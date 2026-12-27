module water_supply

require service
require building_config
require ../figures/walker_actions.das

struct Config {
    spawn_delays : int[5] = fixed_array(1, 3, 7, 15, 29)
    low_desirability : int = 30
    fancy_desirability : int = 30
    fancy_area : int = 4
    no_water_problem : int = 2
}

let settings = Config()

[building(type=water_supply)]
struct WaterSupply : ServiceBuilding {
    function config(var p : building_static_params) {
        p {
            building_size = 2
            cost = (10, 20, 40, 80, 140)
            laborers = 5
            fire_risk = 0
            damage_risk = 0
            min_houses_coverage = 50
            overlay = Overlay.water
            labor_category = LaborCategory.water_health
            fire_proof = true
            info_sound = "Wavs/WELL.WAV"

            meta { text_id = 108; help_link = "message_building_water_supply" }
            flags { keeps_visitor_paths = true; draw_normal_anim = true }
            desirability { value = 4; step = 1; step_size = -1; radius = 4 }
            needs { groundwater = true }

            animations {
                Anim preview { pack = Pack.general; id = 69 }
                Anim base { pack = Pack.general; id = 69 }
                Anim base_work { pos = (42, 10); pack = Pack.general; id = 69; offset = 1; max_frames = 1 }
                Anim fancy { pack = Pack.general; id = 69; offset = 2 }
                Anim fancy_work { pos = (10, 0); pack = Pack.general; id = 69; offset = 3; max_frames = 1 }
            }
        }
    }

    function spawn_figure() {
        let has_water = b.tile.terrain_in_area(b.size, TERRAIN_GROUNDWATER)
        b.has_water_access = uint8(has_water ? 1 : 0)
        if (!has_water) {
            b.show_on_problem_overlay = uint8(settings.no_water_problem)
            return
        }
        let action = int(WaterCarrierAction.roaming)
        if (b.tile.desirability() < settings.low_desirability) {
            self.spawn_halved_service_walker(FigureType.water_carrier, action, settings.spawn_delays)
        } else {
            self.spawn_service_walker(FigureType.water_carrier, action, settings.spawn_delays)
        }
    }

    function update_month() {
        b.base_update_month()
        if (b.num_workers <= 0 || int(b.has_water_access) == 0) {
            return
        }
        let fancy = b.tile.desirability_avg(settings.fancy_area) > settings.fancy_desirability
        b.set_flag(BuildingFlag.fancy, fancy)
        b.set_tiles_image(fancy ? "fancy" : "base")
    }

    function update_graphic() {
        b.base_update_graphic()
        b.set_animation(b.is_fancy ? "fancy_work" : "base_work")
    }
}
