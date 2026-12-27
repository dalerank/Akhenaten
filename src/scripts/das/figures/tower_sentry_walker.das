module tower_sentry_walker

require guard
require figure_config

[figure(type=tower_sentry)]
struct TowerSentryWalker : GuardWalker {
    function config(var p : figure_static_params) {
        p {
            overlay = Overlay.crime
            category = FigureCategory.armed
            max_damage = 40
            attack_value = 6
            is_soldier = true
            terrain_usage = TerrainUsage.walls
            max_roam_length = 800
            missile_delay = 40
            missile_attack_value = 6
            boards_ferry = true

            animations {
                Anim walk { pack = Pack.spr_main; id = 54; max_frames = 12 }
                Anim death { pack = Pack.spr_main; id = 55; max_frames = 8; loop = false }
                Anim fire { pack = Pack.spr_main; id = 56; max_frames = 12 }
                Anim attack { pack = Pack.spr_main; id = 197; max_frames = 12 }
                Anim big_image { pack = Pack.unloaded; id = 25; offset = int(FigureType.tower_sentry) }
            }

            sounds {
                Sound tower_sentry_no_enemies_sighted { file = "guard_e01.wav"; text = "#tower_sentry_no_enemies_sighted" }
                Sound tower_sentry_ready_approaching_enemy { file = "guard_e02.wav"; text = "#tower_sentry_ready_approaching_enemy" }
                Sound tower_sentry_no_trouble_defeating_army { file = "guard_e03.wav"; text = "#tower_sentry_no_trouble_defeating_army" }
                Sound tower_sentry_enemy_is_fierce { file = "guard_e04.wav"; text = "#tower_sentry_enemy_is_fierce" }
                Sound tower_sentry_disease_risk { file = "soldier_disease_risk.wav"; text = "#tower_sentry_disease_risk" }
                Sound tower_sentry_no_food_in_city { file = "soldier_no_food_in_city.wav"; text = "#tower_sentry_no_food_in_city" }
                Sound tower_sentry_need_workers { file = "hunter_ostrich_need_workers.wav"; text = "#hunter_ostrich_need_workers" }
                Sound tower_sentry_gods_are_angry { file = "soldier_gods_are_angry.wav"; text = "#tower_sentry_gods_are_angry" }
                Sound tower_sentry_city_is_bad { file = "hunter_ostrich_city_is_bad.wav"; text = "#hunter_ostrich_city_is_bad" }
                Sound tower_sentry_much_unemployment { file = "hunter_ostrich_much_unemployment.wav"; text = "#hunter_ostrich_much_unemployment" }
                Sound tower_sentry_low_entertainment { file = "soldier_low_entertainment.wav"; text = "#tower_sentry_low_entertainment" }
                Sound tower_sentry_city_is_good { file = "soldier_city_is_good.wav"; text = "#tower_sentry_city_is_good" }
                Sound tower_sentry_city_is_amazing { file = "soldier_city_is_amazing.wav"; text = "#tower_sentry_city_is_amazing" }
            }
        }
    }

    function phrase_key() : string {
        let action = int(f.action_state)
        if (action == int(TowerSentryAction.attack) || action == int(TowerSentryAction.firing)) {
            return "tower_sentry_ready_approaching_enemy"
        }
        return self.guard_phrase("tower_sentry")
    }
}
