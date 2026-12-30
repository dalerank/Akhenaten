module pharaoh_walker

require service_walker
require figure_config

enum Action {
    created = 120
    roaming = 121
}

struct Config {
    roam_length : int = 320
    roam_ticks : int = 50 * 8
}

let settings = Config()

[figure(type=pharaoh)]
struct PharaohWalker : ServiceWalker {
    function config(var p : figure_static_params) {
        p {
            category = FigureCategory.special
            max_damage = 10
            terrain_usage = TerrainUsage.any
            max_roam_length = 320

            animations {
                Anim walk { pack = Pack.spr_main; id = 28; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.pharaoh) }
            }

            sounds {
                Sound pharaoh_inspecting_city { file = "pharaoh_e01.wav"; text = "#pharaoh_inspecting_city" }
                Sound pharaoh_disease_risk { file = "pharaoh_disease_risk.wav"; text = "#pharaoh_disease_risk" }
                Sound pharaoh_no_food_in_city { file = "pharaoh_no_food_in_city.wav"; text = "#pharaoh_no_food_in_city" }
                Sound pharaoh_city_have_no_army { file = "pharaoh_city_have_no_army.wav"; text = "#pharaoh_city_have_no_army" }
                Sound pharaoh_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound pharaoh_gods_are_angry { file = "pharaoh_gods_are_angry.wav"; text = "#pharaoh_gods_are_angry" }
                Sound pharaoh_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound pharaoh_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound pharaoh_low_entertainment { file = "pharaoh_low_entertainment.wav"; text = "#pharaoh_low_entertainment" }
                Sound pharaoh_city_is_good { file = "pharaoh_city_is_good.wav"; text = "#pharaoh_city_is_good" }
                Sound pharaoh_city_is_amazing { file = "pharaoh_city_is_amazing.wav"; text = "#pharaoh_city_is_amazing" }
            }
        }
    }

    function create() {
        f.roam_wander_freely = true
        f.max_roam_length = int16(settings.roam_length)
        f.advance_action(int(Action.created))
    }

    function roaming() {
    }

    function action() {
        if (!f.alive) {
            return
        }
        let state = int(f.action_state)
        if (state == int(Action.created)) {
            f.wait_ticks = int16(0)
            f.advance_action(int(Action.roaming))
        } elif (state == int(Action.roaming)) {
            f.roam_ticks(1)
            f.wait_ticks = int16(int(f.wait_ticks) + 1)
            if (int(f.wait_ticks) > settings.roam_ticks) {
                f.poof()
            }
        }
    }

    function phrase_key() : string {
        var keys : array<string>
        keys.push("pharaoh_inspecting_city")
        keys.add_city_phrases("pharaoh")
        return keys.pick("")
    }
}
